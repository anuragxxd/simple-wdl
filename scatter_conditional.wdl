version 1.1

# Tests: scatter, conditionals (if/then), optional types, select_all, Array types

task classify_number {
  input {
    Int n
  }
  command <<<
    if [ ~{n} -gt 10 ]; then
      echo "large"
    elif [ ~{n} -gt 5 ]; then
      echo "medium"
    else
      echo "small"
    fi
  >>>
  output {
    String category = read_string(stdout())
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

task square {
  input {
    Int n
  }
  command <<<
    echo $(( ~{n} * ~{n} ))
  >>>
  output {
    Int result = read_int(stdout())
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

task summarize {
  input {
    Array[String] categories
    Array[Int] squared_values
  }
  command <<<
    echo "=== Scatter + Conditional Results ==="
    echo "Categories: ~{sep=', ' categories}"
    echo "Squared values: ~{sep=', ' squared_values}"
    echo "Total items: ~{length(categories)}"
  >>>
  output {
    String summary = read_string(stdout())
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

workflow scatter_conditional {
  input {
    Array[Int] numbers = [1, 3, 7, 12, 20, 4]
    Boolean compute_squares = true
  }

  scatter (n in numbers) {
    call classify_number { input: n = n }

    # Conditional: only square numbers > 5
    if (n > 5) {
      call square { input: n = n }
    }
  }

  # select_all filters out None values from conditional results
  Array[Int] squared = select_all(square.result)

  if (compute_squares) {
    call summarize {
      input:
        categories = classify_number.category,
        squared_values = squared
    }
  }

  output {
    Array[String] categories = classify_number.category
    Array[Int] large_squares = squared
    String? summary_text = summarize.summary
  }
}
