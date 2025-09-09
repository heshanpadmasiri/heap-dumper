# Heap Dumper

Helper package for Ballerina to create heap snapshots.

```ballerina
import heshanp/heap_dumper;

public function main() {
    heap_dumper:createHeapDumpAfterHeapSizeExceeds("heap_dump", 1, 10);
    string[] array = [];
    while true {
        array.push(createRandomString());
    }
}

function createRandomString() returns string {
    int length = 1000000000;
    string result = "";
    while length > 0 {
        result += "Hello";
        length -= 1;
    }
    return result;
}

```

## Native image

When used with native image (`--graalvm`) include corresponding graalvm build options
```toml
[build-options]
graalvmBuildOptions = "--enable-monitoring=heapdump,jvmstat"
```
