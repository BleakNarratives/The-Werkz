#!/usr/bin/env bash

# Path to the environment vault
VAULT_PATH="/home/bleaknarratives/The-Werkz/.env.vault"

# Check if the vault already exists to prevent accidental overwriting
if [ -f "$VAULT_PATH" ]; then
    echo "Warning: $VAULT_PATH already exists!"
    echo "Aborting script to prevent overwriting existing keys."
    exit 1
fi

echo "Creating secure API vault at $VAULT_PATH..."

# Write the template file securely
cat << 'EOF' > "$VAULT_PATH"
# The-Werkz API Configuration Vault
# Managed centrally for all services in /The-Werkz

# LLM Providers
GROQ_API_KEY=your_groq_key_here
GEMINI_API_KEY=your_gemini_key_here
OPENROUTER_API_KEY=your_openrouter_key_here

# Payment Systems
STRIPE_SECRET_KEY=your_stripe_key_here
PAYMENT_GATEWAY_URL=your_gateway_url_here
EOF

# Restrict permissions: Only owner can read and write (rw-------)
chmod 600 "$VAULT_PATH"

echo "Vault successfully created with secure permissions (600)."
