import ballerina/io;

public function main() {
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
