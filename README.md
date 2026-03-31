# simple-wdl

Minimal WDL example for Conquest.

## Files

- `main.wdl`: writes `hello.txt` and returns it as a workflow output.

## Conquest Submission Example

Use the GitHub repo URL, a pinned commit SHA, and the primary WDL path:

```json
{
  "workflow_type": "WDL",
  "workflow_type_version": "1.1",
  "workflow_engine": "cromwell",
  "workflow_url": "https://github.com/anuragxxd/simple-wdl",
  "workflow_engine_parameters": {
    "revision": "<commit-sha>",
    "main_workflow_path": "main.wdl"
  },
  "workflow_params": {}
}
```

Expected output:

- `hello_txt`: a file containing `Hello from Conquest`
