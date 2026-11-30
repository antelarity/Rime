{ ... }:
{
  den.aspects.qwen-ask.homeManager =
    { pkgs, ... }:
    {
      home.packages = [
        (pkgs.writeShellApplication {
          name = "qwen-ask";
          runtimeInputs = [
            pkgs.curl
            pkgs.jq
          ];
          text = ''
            prompt="$*"
            input=""
            if [ ! -t 0 ]; then
              input="$(cat)"
            fi

            if [ -z "$prompt" ] && [ -z "$input" ]; then
              echo "usage: qwen-ask <prompt>  (or pipe stdin)" >&2
              exit 1
            fi

            content="$prompt"
            if [ -n "$input" ]; then
              content="$prompt"$'\n\n'"$input"
            fi

            proto="http"
            host="127.0.0.1"
            port="8080"
            path="v1/chat/completions"

            jq -n --arg c "$content" '{
              model: "qwen3.6-35b-a3b",
              messages: [
                { role: "system", content: "Terse CLI worker. Output only the requested result—no greetings, filler, or sign-offs." },
                { role: "user", content: $c }
              ],
              temperature: 0.2
            }' | curl -fsS \
              --retry 25 \
              --retry-delay 1 \
              --retry-all-errors \
              --connect-timeout 5 \
              --max-time 120 \
              "$proto://$host:$port/$path" \
              -H "Content-Type: application/json" \
              -d @- | jq -er '.choices | first | .message.content'
          '';
        })
      ];
    };
}
