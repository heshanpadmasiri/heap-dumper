# Heap Dumper

Helper package for Ballerina to create heap snapshots.

```ballerina
import ballerina/io;

public function main() {
    // Create a heap dump when heap size exceed 10mb sampling at 1 second intervals
    createHeapDumpAfterHeapSizeExceeds("heap_dump", 1, 10);
    string[] array = [];
    while true {
        array.push(createRandomString());
        io:println(array.length(), ", ", getCurrentHeapSizeMB());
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
