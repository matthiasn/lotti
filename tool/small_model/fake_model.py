"""A chat model for tests: a real HTTP server on this machine, no intelligence."""

import json
import random
import re
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

USAGE = {"prompt_tokens": 1000, "completion_tokens": 100}


def reply(text, *, finish="stop", usage=USAGE):
    return 200, {"choices": [{"message": {"content": text}, "finish_reason": finish}], "usage": usage}


class FakeModel:
    """`answer(body)` returns (status, JSON). Requests and their headers are kept."""

    def __init__(self, answer):
        self.requests, fake = [], self

        class Handler(BaseHTTPRequestHandler):
            def log_message(self, *_args):
                pass

            def do_POST(self):
                body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
                fake.requests.append((dict(self.headers), body))
                status, payload, *headers = answer(body)
                content = json.dumps(payload).encode()
                self.send_response(status)
                for name, value in headers:
                    self.send_header(name, value)
                self.send_header("Content-Length", str(len(content)))
                self.end_headers()
                self.wfile.write(content)

        self.server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
        self.url = f"http://127.0.0.1:{self.server.server_port}/v1"

    def __enter__(self):
        threading.Thread(target=self.server.serve_forever, kwargs={"poll_interval": 0.01}, daemon=True).start()
        return self

    def __exit__(self, *_args):
        self.server.shutdown()
        self.server.server_close()


def speak(body):
    """Say every fact of a generator prompt aloud, wrapped in words picked by its text."""
    prompt = body["messages"][0]["content"]
    german = "voice memo in German" in prompt
    rng = random.Random(prompt)
    pick = lambda *options: rng.choice(options)
    parts = []
    for fact in re.findall(r"^- (The task.*|When.*|How long.*|How pressing.*|Later.*|The steps.*(?:\n  \d.*)+)", prompt, re.M):
        head, _, value = fact.partition(": ") if "\n" not in fact else fact.partition("\n")
        quoted = re.findall(r"['\"]([^'\"]*(?:'s [^'\"]*)?)['\"]", value) if value[:1] in "'\"f" else []
        if "\n" in fact:
            for line in value.splitlines():
                step, _, done = re.sub(r"^\s*\d+\. ", "", line).partition(" (the speaker")
                if done:
                    parts.append(f"{step}, das ist schon erledigt" if german else f"{step}, that is already done")
                else:
                    parts.append(pick("dann", "danach", "und dann noch") + f" muss ich {step}" if german else pick("then", "after that", "and I need to") + f" {step}")
        elif head.startswith("The task"):
            parts.append(pick("also ich muss", "ähm ich muss mal", "so, ich will") + f" {value}" if german else pick("okay so I need to", "um I have to", "right, I want to") + f" {value}")
        elif head.startswith("Later"):
            idea, _, phrase = value.partition(". The sentence, with that step in place of the dots: ")
            parts.append(phrase[1:-1].replace("…", idea))
        elif len(quoted) == 2:
            parts.append(f"{quoted[0]}, ach nein, {quoted[1]}" if german else f"{quoted[0]}, no wait, {quoted[1]}")
        else:
            parts.append(quoted[0])
    fillers = ("äh", "halt", "genau", "na ja", "ach ja", "eben") if german else ("um", "you know", "well", "so yeah", "anyway", "right")
    return reply(" ".join(f"{part}, {rng.choice(fillers)}," for part in parts) + (" und das ist es für mich" if german else " and that is it for me"))
