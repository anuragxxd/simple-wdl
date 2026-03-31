version 1.1

task say_hello {
  command <<<
    echo "Hello from Conquest" > hello.txt
  >>>

  output {
    File hello_txt = "hello.txt"
  }

  runtime {
    docker: "ubuntu:24.04"
  }
}

workflow simple_wdl {
  call say_hello

  output {
    File hello_txt = say_hello.hello_txt
  }
}
