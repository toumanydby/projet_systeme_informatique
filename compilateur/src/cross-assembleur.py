class InstructionList:
    def __init__(self, filename, output):
        self.filename = filename
        self.output = output

    def write_lines_to_file(self, lines):
   
        try:
            with open(self.output, "a") as file:
                file.writelines(lines)

        except TypeError as e:
            print(f"TypeError: The 'lines' argument must be a list of strings. Error Details: {e}")
        except OSError as e:
            print(f"OSError: An operating system error occurred while writing to the file.  Details: {e}")
        except Exception as e:
            print(f"An unexpected error occurred: {e}")
            print(
                "The file may not have been written, or the contents may be incomplete."
            )


    def process_line(self, line):
        words_list = line.split()
        if not words_list:
            return

        new_instructions = []

        if words_list[0] == "ADD":
            new_instructions = [
                f"LOAD 0 {words_list[2]} \n",
                f"LOAD 1 {words_list[3]} \n",
                f"ADD 1 1 0 \n",
                f"STORE {words_list[1]} 1 \n"
            ]
        elif words_list[0] == "SUB":
            new_instructions = [
                f"LOAD 0 {words_list[2]} \n",
                f"LOAD 1 {words_list[3]} \n",
                f"SUB 1 1 0 \n",
                f"STORE {words_list[1]} 1 \n"
            ]
        elif words_list[0] == "MUL":
            new_instructions = [
                f"LOAD 0 {words_list[2]} \n",
                f"LOAD 1 {words_list[3]} \n",
                f"MUL 1 1 0 \n",
                f"STORE {words_list[1]} 1 \n"
            ]
        elif words_list[0] == "OR":
            new_instructions = [
                f"LOAD 0 {words_list[2]} \n",
                f"LOAD 1 {words_list[3]} \n",
                f"OR 1 1 0 \n",
                f"STORE {words_list[1]} 1 \n"
            ]
        elif words_list[0] == "AND":
            new_instructions = [
                f"LOAD 0 {words_list[2]} \n",
                f"LOAD 1 {words_list[3]} \n",
                f"AND 1 1 0 \n",
                f"STORE {words_list[1]} 1 \n"
            ]  
        elif words_list[0] == "NOT":
            new_instructions = [
                f"LDR 0 {words_list[2]} \n",
                f"NOT 1 0 \n",
                f"STORE {words_list[1]} 1 \n"
            ]
        elif words_list[0] == "EQU":
            new_instructions = [
                f"LOAD 0 {words_list[2]} \n",
                f"LOAD 1 {words_list[3]} \n",
                f"EQU 1 1 0 \n",
                f"STORE {words_list[1]} 1 \n"
            ]
        else:
            new_instructions = [line]
            
        if new_instructions:
            self.write_lines_to_file(new_instructions)

            
    def read_file_and_process(self):
        try:
            with open(self.filename, "r") as file:
                for line in file:
                    self.process_line(line)
        except FileNotFoundError:
            print(f"Error: File not found: {self.filename}")
        except Exception as e:
            print(f"An error occurred while reading the file: {e}")


if __name__ == "__main__":
    filename = "output.asm"
    object = InstructionList(filename, "test-output.txt")
    object.read_file_and_process()