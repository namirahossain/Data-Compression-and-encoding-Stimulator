# Data-Compression-and-encoding-Stimulator
The Data Compression and Encoding Simulator is an 8086 Assembly Language project designed to demonstrate basic data compression, encoding, decoding, and error detection techniques. It has six features: Character Frequency Analysis, Run-Length Encoding (RLE), Run-Length Decoding, Binary Encoding and Decoding, Parity-Based Error Detection, and File-Based Input and Output.

Feature 1: Character Frequency Analysis
Determines how frequently each character appears in an input text. It accepts a string
as input and initializes a frequency array and displays the frequency of each character
that appears.

Feature 2: Run-Length Encoding (RLE)
Compresses the data length by replacing each consecutive group of identical
character with that character and the number of times it appears consecutively. The
output will have the character and the counter separated by “ : ”. And “ ; ” between each
run pair.
Example: Input→aaaabbbccc33333fff6666
Output→a:4;b:3;c:3;3:5;f:3;6:4

Feature 3: Run-Length Decoding
Gets the original data back from its compressed version by reading each runs count
and character.
Example: Input→a:4;b:3;c:3;3:5;f:3;6:4
Output→aaaabbbccc33333fff6666

Feature 4: Binary Encoding and Decoding
Converts the input text into its binary form and converts the binary form back into its
original form.

Feature 5: Error Detection (Using parity bits)
Detects transmission errors using parity bits. It generates parity bits for the binary
data and checks whether the received data contains any error. The user will be able to
manually flip a bit in the transmitted binary data.
The program first converts the input message into an 8-bit binary, counts the number of
1s in each byte, generates an even parity bit for each byte, displays the binary data
with its parity bits and then asks the user whether they want to simulate an error.
If the user flips any of the bits, it will show an error message. This function only detects
error.

Feature 6: File-Based Input and Output
Allows users to read text from an input file and process the text using the algorithms

mentioned above and save the resulting output into another file.
The program will use DOS interrupt INT 21H to perform file operations. It will use the
function 3DH to open and read an input file, 3FH to read its contents, 3CH to create an
output file, 40H to write the processed results into it and 3EH to close the file. The
program will also check the carry flag to detect file-related errors, such as when the
input file does not exist.
The program will have options of either entering the input manually or entering a file.
