// input make run ARGS="aaa bbb"
// CommandLine.arguments
// [".build/arm64-apple-macosx/debug/Compiler-Swift", "aaa", "bbb"]

@main
struct AppMain{
    static func main(){
        if(CommandLine.arguments.count>=2){
            let args = CommandLine.arguments[1]
            print(".globl _main")
            print("_main:")
            print("     mov x0, #\(args)")
            print("     ret")
        }else{
            print("\u{001B}[31mError!\u{001B}[0m")
            print("\u{001B}[32mUsage: make run ARGS=options\u{001B}[0m")
        }
    }
}

