import type { Run } from "@cursor/sdk";

export async function streamRunToConsole(run: Run): Promise<void> {
  for await (const event of run.stream()) {
    if (event.type === "assistant") {
      for (const block of event.message.content) {
        if (block.type === "text" && block.text.trim()) {
          process.stdout.write(block.text);
        }
      }
    } else if (event.type === "tool_call" && "name" in event) {
      const name = (event as { name?: string }).name;
      if (name) {
        process.stdout.write(`\n[tool: ${name}]\n`);
      }
    }
  }
  process.stdout.write("\n");
}
