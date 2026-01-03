// input make run ARGS="aaa bbb"
// CommandLine.arguments
// [".build/arm64-apple-macosx/debug/Compiler-Swift", "aaa", "bbb"]
import Foundation

@main
struct AppMain{
    static func main(){
        //        var token:Token = Token()
        if(CommandLine.arguments.count<2){
            return
        }
        let args = CommandLine.arguments[1]
        let text = Array(args)
//        var parseResult:ParseResult
        // 初回読み出し
//        parseResult = strtol(start:0,text:text)
        print("text : \(text)")
        var token:Token = tokenize(text: text)
        print(".globl _main")
        print("_main:")
        print("     mov x0, #\(expectNumber(token: &token))")
        while !at_eof(token: token){
            // +か判定
            if(consume(token:&token,op: "+")){
                // +の場合の処理
                print("     add x0, x0, #\(expectNumber(token: &token))")
                continue
            }
            // -か判定
            expect(token: &token, op: "-")
            print("     sub x0, x0, #\(expectNumber(token: &token))")
            
        }
        print("     ret\n")
        return
//        print("     mov x0, #\(parseResult.value)")
//        
//        while parseResult.index<text.count{
//            if(text[parseResult.index]=="+"){
//                // index+1してstrtol
//                parseResult = strtol(start: parseResult.index+1, text: text)
//                
//                print("     add x0, x0, #\(parseResult.value)")
//                continue
//            }
//            if(text[parseResult.index]=="-"){
//                // index+1してstrtol
//                parseResult = strtol(start: parseResult.index+1, text: text)
//                print("     sub x0, x0, #\(parseResult.value)")
//                continue
//            }
//            print("Error: 予期しない文字です : \(text[parseResult.index])\n")
//            exit(1)
//        }
    }
    
    static func consume(token:inout Token,op:Character)->Bool{
        // トークンの種類が記号以外または、現在のtokenのsymbolの値と
        // 指定された記号が一致していない場合、falseを返却
        // あっている場合には引数のopだとみなしtrueを返す
        if token.TokenKind != TokenKind.TK_RESERVED || token.symbol! != op {
            return false
        }
        token = token.next!
        return true
    }
    
    static func expect(token:inout Token,op:Character){
        if token.TokenKind != TokenKind.TK_RESERVED || token.symbol! != op {
            // 不正な記号として処理終了
            print("\(op)ではありません")
            exit(1)
        }
        token = token.next!
    }
    
    
    static func printTokens(_ head:Token?){
        print("print tokens")
        var cur = head
        while let t = cur {
            print("kind : \(String(describing: t.TokenKind)), symbol: \(t.symbol ?? "-"), val : \(t.val ?? -1)")
            cur = t.next
        }
    }
    
    // トークンの末尾かどうか判定する
    static func at_eof(token:Token)->Bool{
        return token.TokenKind == TokenKind.TK_EOF
    }
    
    // 数値を取得する関数
    static func strtol(start:Int,text:[Character])->ParseResult{
        var i = start
        //  1  -> +
        // -1  -> -
        var sign = 1
        var value = 0
        
        if(text[i]=="-"){
            // -〇〇という数字
            // -19
            sign = -1
            i+=1
        }else if(text[i]=="+"){
            i+=1
        }
        // 数字の場合
        // 記号は一度しか出ないので(21 or +21 or -21など)
        while i<text.count,let digit = text[i].wholeNumberValue{
            // 奇数倍して端数を足す
            value = value * 10 + digit
            i+=1
        }
        return ParseResult(value:sign*value,index:i)
    }
    //func tokenize()->Token{
    //
    //}
    //
    // 次のトークンが期待している記号の時には、トークンを一つ読み進めて真を返す
    static func consume(op:Character)->Bool{
        return true
    }
    
    // トークンようのLinkedListを作成する
    static func tokenize(text:[Character])->Token{
        // 先頭トークン
        var head:Token = Token()
        // LinkedListの先頭ポインタ
        // 先頭の参照を渡す
        var cur = head
        var i:Int = 0
        while(i<text.count){
            let c = text[i]
//            print("c : \(c)")
//            print("c.isNumber : \(c.isNumber)")
            // 引数として空白が渡されることはないと思うが、一旦スペースは除外する
            if(c.isWhitespace){
                i+=1
                continue
            }
            // 記号の時は記号トークンを作成する
            if(c == "+" || c == "-"){
                cur = newToken(tokenKind: TokenKind.TK_RESERVED, beforeToken: cur, symbol: c)
                i+=1
                continue
            }
            if(c.isNumber){
                cur = newToken(tokenKind: TokenKind.TK_NUM, beforeToken: cur, symbol: c)
                // 数値に変換する
                let parseResult = strtol(start: i, text: text)
//                print("parseResult.value : \(parseResult.value)")
                // 値を代入する
                cur.val = parseResult.value
                // iを数値分動かす
                i = parseResult.index
                continue
            }
            
            print("エラーです")
            exit(1)
        }
        // 終了
        _ = newToken(tokenKind: TokenKind.TK_EOF, beforeToken: cur, symbol: "\0")
        
        return head.next!
        
        
    }
    // 新しいトークンを作成する
    // tokenKind:TokenKind : トークンの種類
    // token:Token: LinkedListの先頭トークンのポインタ
    // symbol:Character: 記号
    static func newToken(tokenKind:TokenKind,beforeToken:Token,symbol:Character)->Token{
        let token = Token()
        token.TokenKind = tokenKind
        token.symbol = symbol
        // 前のリンクリストにトークンを詰める
        beforeToken.next = token
        return token
    }
    
    // 数値を取りだして、トークンを進める
    // token:Token LinkedListの先頭ポインタ
    static func expectNumber(token:inout Token)->Int{
        if(token.TokenKind != TokenKind.TK_NUM){
            print("数ではありません")
        }
        // 数字を取り出す
        var val:Int = token.val!
        // 次のトークンを設定
        token = token.next!
        return val
    }
    
}



// strtolの返却クラス
struct ParseResult{
    let value:Int
    let index:Int
}

enum TokenKind{
    // 記号
    case TK_RESERVED
    // number 0~9
    case TK_NUM
    case TK_EOF
}

// LinkedListに使用するトークン
final class Token{
    // Token種類
    var TokenKind:TokenKind?
    // 次のトークンクラスを格納する
    var next:Token?
    // TK_NUMの場合に値を保存する
    var val:Int?
    // 記号
    var symbol:Character?
    
}
