# Calibrating Lotti's context estimate against Mistral

**14 December 2026 · 16 live requests · Four model snapshots**

The previous estimate missed up to 3,498 input tokens on a list of 160
synthetic task IDs. After accounting for UUIDs and CJK characters in mixed
text, the revised estimate covered every observed count. The largest
overestimate was 3,352 tokens on DeepSeek with Chinese text (48%). Near a
window boundary this can refuse a request the provider would accept.

| Synthetic project input | Previous estimate | Revised estimate | DeepSeek V4.1 Flash | Large 4 | Ministral 3B | Small |
|---|---:|---:|---:|---:|---:|---:|
| Opening with six tools | 2,969 | 2,969 | 2,945 | 2,791 | 2,834 | 2,846 |
| Add 160 task rows | 5,769 | 9,609 | 7,866 | 7,534 | 9,255 | 9,267 |
| Add Chinese text | 8,729 | 10,393 | 7,041 | 7,911 | 9,490 | 9,502 |
| Add English prose | 6,029 | 6,029 | 5,286 | 5,132 | 5,355 | 5,367 |

## What ran

The [project routing experiment](2026-12-13_mistral_project_cache_keys.md)
supplied the same two synthetic messages and six tool definitions, without
the random marker. Each variant appended one suffix to the user message.

- The task rows were a compact JSON array. Each object had an `id` generated
  by UUIDv5 in the URL namespace for `synthetic-0` through `synthetic-159`
  and a `status` of `open`.
- Chinese text repeated “检查进度、行动项目和截止日期。” 512 times.
- English prose repeated “Review open work, keep approvals pending and
  confirm the next step.” 180 times with a trailing space each time.

A temporary client sent each body once to Mistral chat completions with
automatic tool choice, temperature 0.3, streaming off and an eight-token
output cap. The four model columns show `usage.prompt_tokens`. A temporary
Flutter test passed the same messages, tools and choice to
[`estimateConversationInput`](../../lib/features/ai/conversation/context_budget.dart).
The previous estimate used the larger of the word estimate and UTF-8 bytes
divided by four, rounded up.

## Scope of enforcement

The global Mistral `GET /v1/models` response reported the following
`max_context_length` values on the measurement date.

| Model ID | Tokens |
|---|---:|
| `deepseek-v4-1-flash-1017` | 1,048,576 |
| `mistral-large-4-0` | 1,048,576 |
| `ministral-3b-2512` | 131,072 |
| `mistral-small-2603` | 262,144 |

The [runtime policy](../../knowledge/features/ai/conversations-and-tools.md#context-budgets)
uses these exact routes. The extra margin is an engineering choice.
The fixtures used to tune the estimate are also the ones reported here.
They establish neither a tokenizer error bound nor a reduction in failed
wakes. Longer histories, mixed languages, image inputs and actual tool
loops need independent measurement. Compare total cost per successful
wake, corrections retained and provider overflow rates before extending
enforcement to another route.
