# anthropic

Use this package when a program starts a run of a scheduled task saved on claude.ai. `Anthropic.Routine.Fire` holds the task's fire address and its token, and posts a text over an `HTTP.Client` from http-client; the answer names the session that runs.

## Laws

- The request is a `POST` to the task's fire address with the token as a bearer, `anthropic-version`, `anthropic-beta` and a JSON body that holds the text.
- A 2xx answer that names a session gives that session and its address on claude.ai.
- A 429 is a reached hourly limit, with the seconds of `Retry-After` when given. It and every other 4xx are certain to have started no session.
- A 5xx, no answer, and a 2xx that names no session leave it unknown whether a session started.
- Neither the value's description nor a refusal holds the token.
