#[pyo3::pymodule]
mod action_lib {

    use analysis_v2::analysis::{ActionGraphContainer, Artifact, PathFragment};
    use prost::Message;
    use pyo3::exceptions::PyIOError;
    use pyo3::prelude::*;
    use std::collections::HashMap;
    use std::io::Result;
    use std::{fs::File, io::Read};

    struct ActionInfo {
        target: String,
        mnemonic: String,
        command: Vec<String>,
        outputs: Vec<String>,
    }

    const DEFAULT_ARTIFACT: Artifact = Artifact {
        id: 0,
        path_fragment_id: 0,
        is_tree_artifact: false,
    };

    fn load_action_graph(file_path: String) -> Result<ActionGraphContainer> {
        let mut file = File::open(file_path)?;
        let mut buffer = Vec::new();
        file.read_to_end(&mut buffer)?;
        ActionGraphContainer::decode(buffer.as_slice()).map_err(|e| e.into())
    }

    fn extract_target_id_map(action_graph: &ActionGraphContainer) -> HashMap<u32, String> {
        action_graph
            .targets
            .iter()
            .map(|target| (target.id, target.label.clone()))
            .collect()
    }

    fn extract_artifact_id_map(action_graph: &ActionGraphContainer) -> HashMap<u32, Artifact> {
        action_graph
            .artifacts
            .iter()
            .map(|artifact| (artifact.id, artifact.clone()))
            .collect()
    }

    fn resolve_artifact_path(
        artifact: &Artifact,
        path_fragment_map: &HashMap<u32, PathFragment>,
    ) -> String {
        let mut fragments = Vec::new();
        let mut current_fragment_id = artifact.path_fragment_id;

        while let Some(fragment) = path_fragment_map.get(&current_fragment_id) {
            fragments.push(fragment.label.clone());
            current_fragment_id = fragment.parent_id;
        }

        fragments.reverse();
        fragments.join("/")
    }

    fn extract_path_fragment_id_map(
        action_graph: &ActionGraphContainer,
    ) -> HashMap<u32, PathFragment> {
        action_graph
            .path_fragments
            .iter()
            .map(|pf| (pf.id, pf.clone()))
            .collect()
    }

    fn extract_action_info(action_graph: &ActionGraphContainer) -> Vec<ActionInfo> {
        let target_map = extract_target_id_map(&action_graph);
        let artifact_id_map = extract_artifact_id_map(&action_graph);
        let path_fragment_map = extract_path_fragment_id_map(&action_graph);
        let mut actions_info = Vec::new();
        for action in &action_graph.actions {
            let target: String = target_map.get(&action.target_id).unwrap().clone();
            let command = action.arguments.clone();
            actions_info.push(ActionInfo {
                target: target,
                command: command,
                mnemonic: action.mnemonic.clone(),
                outputs: action
                    .output_ids
                    .iter()
                    .map(|v| {
                        resolve_artifact_path(
                            artifact_id_map.get(v).unwrap_or(&DEFAULT_ARTIFACT),
                            &path_fragment_map,
                        )
                    })
                    .collect(),
            });
        }
        actions_info
    }

    type PyActionsGraph = HashMap<String, Vec<HashMap<String, Vec<String>>>>;

    #[pyfunction]
    fn get_action_graph(file_path: String) -> PyResult<PyActionsGraph> {
        let action_graph = load_action_graph(file_path).map_err(|e| {
            PyErr::new::<PyIOError, _>(format!("Failed to create ActionGraphContainer: {}", e))
        })?;

        let mut actions_graph_map: PyActionsGraph = HashMap::new();

        for action_info in extract_action_info(&action_graph) {
            let mut action_dict = HashMap::new();

            if !action_info.command.is_empty() {
                action_dict.insert("command".to_string(), action_info.command);
            }

            if !action_info.outputs.is_empty() {
                action_dict.insert("outputs".to_string(), action_info.outputs);
            }

            action_dict.insert("mnemonic".to_string(), vec![action_info.mnemonic]);

            if actions_graph_map.contains_key(&action_info.target) {
                actions_graph_map
                    .get_mut(action_info.target.as_str())
                    .unwrap()
                    .push(action_dict);
            } else {
                actions_graph_map.insert(action_info.target, vec![action_dict]);
            }
        }

        Ok(actions_graph_map)
    }
}
