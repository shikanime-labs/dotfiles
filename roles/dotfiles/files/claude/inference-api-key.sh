#!/bin/sh
grep '^INFERENCE_API_KEY=' "$HOME/.hermes/.env" | cut -d= -f2-
