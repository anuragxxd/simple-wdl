version 1.1

# Reusable math tasks - used as import target for subworkflow tests

task add {
  input {
    Int a
    Int b
  }
  command <<<
    echo $(( ~{a} + ~{b} ))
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

task multiply {
  input {
    Int a
    Int b
  }
  command <<<
    echo $(( ~{a} * ~{b} ))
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
