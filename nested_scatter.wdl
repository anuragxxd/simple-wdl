version 1.1

# Tests: nested scatter (scatter inside scatter), flatten, Array[Array[...]], complex data flow

task compute_cell {
  input {
    Int row
    Int col
    String operation
  }
  command <<<
    if [ "~{operation}" = "add" ]; then
      echo $(( ~{row} + ~{col} ))
    elif [ "~{operation}" = "multiply" ]; then
      echo $(( ~{row} * ~{col} ))
    else
      echo $(( ~{row} - ~{col} ))
    fi
  >>>
  output {
    Int value = read_int(stdout())
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

task sum_array {
  input {
    Array[Int] values
    String label
  }
  command <<<
    SUM=0
    for v in ~{sep=' ' values}; do
      SUM=$(( SUM + v ))
    done
    echo "~{label}: $SUM"
  >>>
  output {
    String result = read_string(stdout())
    Int total = read_int(stdout())
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

task build_matrix_report {
  input {
    Array[String] row_sums
    Array[Int] all_values
  }
  command <<<
    echo "=== Matrix Computation Report ==="
    echo "Row summaries:"
    for line in "~{sep='" "' row_sums}"; do
      echo "  $line"
    done
    echo ""
    echo "Total cells computed: ~{length(all_values)}"
    GRAND=0
    for v in ~{sep=' ' all_values}; do
      GRAND=$(( GRAND + v ))
    done
    echo "Grand total: $GRAND"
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

workflow nested_scatter {
  input {
    Array[Int] rows = [1, 2, 3]
    Array[Int] cols = [10, 20, 30]
    String operation = "add"
  }

  # Nested scatter: for each row, iterate over all columns
  scatter (r in rows) {
    scatter (c in cols) {
      call compute_cell {
        input:
          row = r,
          col = c,
          operation = operation
      }
    }
    # Inner scatter produces Array[Int] per row
    Array[Int] row_values = compute_cell.value

    call sum_array {
      input:
        values = row_values,
        label = "row_~{r}"
    }
  }

  # flatten converts Array[Array[Int]] -> Array[Int]
  Array[Int] all_values = flatten([row_values[0], row_values[1], row_values[2]])

  call build_matrix_report {
    input:
      row_sums = sum_array.result,
      all_values = all_values
  }

  output {
    Array[Array[Int]] matrix = row_values
    Array[String] row_summaries = sum_array.result
    File matrix_report = build_matrix_report.report
  }
}
