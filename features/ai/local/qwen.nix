{ ... }:
{
  den.aspects.ai.local.qwen.homeManager =
    { pkgs, ... }:
    {
      home.packages = [
        (pkgs.writeShellApplication {
          name = "qwen";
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
              echo "usage: qwen <prompt>  (or pipe stdin)" >&2
              exit 1
            fi

            content="$prompt"
            if [ -n "$input" ]; then
              if [ -n "$prompt" ]; then
                content="$prompt"$'\n\n'"$input"
              else
                content="$input"
              fi
            fi

            # default to the 9b model from the nilo model set
            model="''${MODEL:-qwen3.5:9b}"
            host="''${OLLAMA_HOST:-127.0.0.1}"
            port="''${OLLAMA_PORT:-11434}"
            base="http://$host:$port"

            # fail loudly when ollama is down; curl retries would hide the error
            if ! tags="$(curl -fsS --connect-timeout 5 --max-time 10 "$base/api/tags")"; then
              echo "qwen: cannot reach Ollama at $base (is ollama.service running?)" >&2
              exit 1
            fi

            # check the model tag before generating; a bare "qwen3.5" also matches its :<tag> variants
            if ! printf '%s' "$tags" | jq -e --arg m "$model" \
              '.models[]? | select(.name == $m or (.name | startswith($m + ":")))' >/dev/null; then
              echo "Model '$model' not found. Run: ollama pull $model" >&2
              available="$(printf '%s' "$tags" | jq -r '[.models[]?.name] | join(", ")')"
              if [ -n "$available" ]; then
                echo "Available: $available" >&2
              fi
              exit 1
            fi

            if ! response="$(jq -n --arg m "$model" --arg p "$content" '{
              model: $m,
              prompt: $p,
              stream: false,
              system: "Terse CLI worker. Output only the requested result - no greetings, filler, or sign-offs.",
              options: { temperature: 0.2 }
            }' | curl -fsS \
              --retry 25 \
              --retry-delay 1 \
              --retry-all-errors \
              --connect-timeout 5 \
              --max-time 300 \
              "$base/api/generate" \
              -H "Content-Type: application/json" \
              -d @-)"; then
              echo "qwen: request to $base failed" >&2
              exit 1
            fi

            # ollama returns http 200 with an error body for some failures
            if printf '%s' "$response" | jq -e 'has("error")' >/dev/null; then
              printf 'qwen: %s\n' "$(printf '%s' "$response" | jq -r '.error')" >&2
              exit 1
            fi

            printf '%s' "$response" | jq -er '.response'
          '';
        })
      ];
    };
}
