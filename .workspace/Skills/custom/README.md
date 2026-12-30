# Custom skills

This package holds skills the workspace adds for itself, alongside the
template-provided skills in `.workspace/Skills/core/`.

- Template releases replace `core/` but never touch `custom/`.
- Create custom skills with the `workspace_skill_creation` skill, and link
  each one into `.agents/skills/` the same way as core skills:

```sh
ln -sfn ../../.workspace/Skills/custom/<skill-name> .agents/skills/<skill-name>
```

- A builder repository (the template itself) may keep this package empty.
