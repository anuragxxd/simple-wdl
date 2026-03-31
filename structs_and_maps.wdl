version 1.1

# Tests: struct types, Map types, Pair types, scatter over structs, string interpolation

struct Sample {
  String name
  String organism
  Int read_count
}

task describe_sample {
  input {
    String name
    String organism
    Int read_count
  }
  command <<<
    echo "Sample: ~{name}"
    echo "  Organism: ~{organism}"
    echo "  Reads: ~{read_count}"
    if [ ~{read_count} -ge 1000 ]; then
      echo "  QC: PASS"
    else
      echo "  QC: LOW_COVERAGE"
    fi
  >>>
  output {
    String report = read_string(stdout())
    Boolean passed_qc = read_count >= 1000
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

task lookup_reference {
  input {
    String organism
    Map[String, String] reference_map
  }
  command <<<
    echo "~{reference_map[organism]}"
  >>>
  output {
    String reference = read_string(stdout())
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

task final_report {
  input {
    Array[String] sample_reports
    Array[Pair[String, String]] sample_references
  }
  command <<<
    echo "=== Final Report ==="
    echo ""
    echo "--- Sample Details ---"
    cat <<'REPORTS'
    ~{sep='\n' sample_reports}
    REPORTS
    echo ""
    echo "Total samples processed: ~{length(sample_reports)}"
    echo "References assigned: ~{length(sample_references)}"
  >>>
  output {
    File report_file = stdout()
  }
  runtime {
    docker: "ubuntu:24.04"
    cpu: 1
    memory: "512 MB"
  }
}

workflow structs_and_maps {
  input {
    Array[Sample] samples = [
      {"name": "S001", "organism": "SARS-CoV-2", "read_count": 5000},
      {"name": "S002", "organism": "Influenza_A", "read_count": 200},
      {"name": "S003", "organism": "SARS-CoV-2", "read_count": 12000},
      {"name": "S004", "organism": "Zika", "read_count": 800}
    ]

    Map[String, String] reference_genomes = {
      "SARS-CoV-2": "NC_045512.2",
      "Influenza_A": "NC_007366.1",
      "Zika": "NC_012532.1"
    }
  }

  # Scatter over struct array
  scatter (sample in samples) {
    call describe_sample {
      input:
        name = sample.name,
        organism = sample.organism,
        read_count = sample.read_count
    }

    call lookup_reference {
      input:
        organism = sample.organism,
        reference_map = reference_genomes
    }

    Pair[String, String] sample_ref = (sample.name, lookup_reference.reference)
  }

  call final_report {
    input:
      sample_reports = describe_sample.report,
      sample_references = sample_ref
  }

  output {
    Array[String] reports = describe_sample.report
    Array[Boolean] qc_results = describe_sample.passed_qc
    File full_report = final_report.report_file
  }
}
