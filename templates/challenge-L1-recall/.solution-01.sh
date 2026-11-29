jq -r '[.items[] | select(.status.phase != "Running") | .metadata.name] | sort | join(",")' ~/pods.json > /tmp/answer.txt
examinerctl task wait verify_answer --timeout 30s
