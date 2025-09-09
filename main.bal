import ballerina/io;

public function main() {
    createHeapDumpWithInterval("heap_dump", 10);
    int i = 0;
    while i < int:MAX_VALUE {
        if i % 100 == 0 {
            io:println(i);
        }
        i += 1;
    }
}
