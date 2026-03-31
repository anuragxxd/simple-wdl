version 1.1

# Tests: subworkflow imports, aliased imports, cross-task data flow via imported tasks

import "tasks/math.wdl" as math

task format_result {
  input {
    Int value
    String label
  }
  command <<<
    echo "~{label}: ~{value}"
  >>>
  output {
    String formatted = read_string(stdout())
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

task write_report {
  input {
    Array[String] lines
  }
  command <<<
    echo "=== Import + Multi-step Calculation Report ==="
    ~{sep='\n echo ' prefix('"', lines)}
    cat <<'EOF'
    ~{sep='\n' lines}
    EOF
    echo "Total calculations: ~{length(lines)}"
  >>>
  output {
    File report = stdout()
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

workflow subworkflow_imports {
  input {
    Int x = 5
    Int y = 3
    Int z = 7
  }

  # Use imported add task
  call math.add as add_xy { input: a = x, b = y }
  
  # Use imported multiply task
  call math.multiply as mul_xz { input: a = x, b = z }

  # Chain: add result of first two into another add
  call math.add as add_combined {
    input:
      a = add_xy.result,
      b = mul_xz.result
  }

  # Scatter over multiple operations using imported tasks
  Array[Int] factors = [2, 3, 4]
  scatter (f in factors) {
    call math.multiply as scale {
      input:
        a = add_combined.result,
        b = f
    }
    call format_result {
      input:
        value = scale.result,
        label = "scaled_by_~{f}"
    }
  }

  call write_report {
    input:
      lines = format_result.formatted
  }

  output {
    Int sum_xy = add_xy.result
    Int product_xz = mul_xz.result
    Int combined = add_combined.result
    Array[Int] scaled_results = scale.result
    File calculation_report = write_report.report
  }
}
