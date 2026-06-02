import '../ports.dart';

/// [AiParser] 暫時實作:本地佔位,不送任何資料出機。
/// 之後換成走 tunnel MCP 的本地 LLM adapter(介面不變)。
class StubAiParser implements AiParser {
  @override
  Future<AiProposal> parse(String text) async {
    // 先把整句當待辦標題;真正的「自然語言→結構」交給日後的 LLM。
    return AiProposal(taskTitle: text, raw: '{"stub":true}');
  }
}
