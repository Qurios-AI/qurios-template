# Contributing to Qurios

Thank you for your interest in contributing to Qurios! This document provides guidelines for contributing to the project.

## Project Structure

Qurios is split across four repositories:

| Repository | Language | What to Contribute |
|------------|----------|-------------------|
| [qurios-all-tooluse](https://github.com/Qurios-AI/qurios-all-tooluse) | Python | Query engine, LLM integrations, API endpoints |
| [qurios-memory-generation-pipeline](https://github.com/Qurios-AI/qurios-memory-generation-pipeline) | TypeScript | Content processors, memory generation, mind management |
| [qurios-collab-interface](https://github.com/Qurios-AI/qurios-collab-interface) | TypeScript | UI components, pages, frontend features |
| [qurios-documentation](https://github.com/Qurios-AI/qurios-documentation) | Markdown | Documentation improvements, diagrams, guides |

This template repository (`qurios-template`) contains setup scripts, examples, and onboarding materials.

## How to Contribute

### Reporting Issues

- Use the GitHub Issues tab on the relevant repository
- Include steps to reproduce the issue
- Include your environment details (OS, Node/Python version, etc.)
- If the issue spans multiple repos, open it on `qurios-template`

### Submitting Changes

1. Fork the relevant repository
2. Create a feature branch from `main`
3. Make your changes
4. Test locally (see setup instructions in README.md)
5. Submit a pull request with a clear description

### Pull Request Guidelines

- Keep PRs focused on a single change
- Update documentation if your change affects setup or usage
- Add comments for non-obvious logic
- Test your changes against the local development setup

## Development Setup

See the [README.md](README.md) for full setup instructions.

Quick start:
```bash
git clone https://github.com/Qurios-AI/qurios-template.git
cd qurios-template
./scripts/setup.sh
```

## Code Style

- **Python (Query Engine):** Follow PEP 8, use type hints
- **TypeScript (Memory Pipeline, Frontend):** Follow the existing ESLint configuration
- **Markdown (Docs):** Use ATX-style headers, wrap lines at 120 characters

## Questions?

Open a Discussion on the `qurios-template` repository for general questions about the project.
