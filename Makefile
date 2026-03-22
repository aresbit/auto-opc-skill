# ── project ────────────────────────────────────────────────────────────────────
SKILL_NAME   := auto-opc-skill
SKILLS_DIR   := $(HOME)/.claude/skills
INSTALL_DIR  := $(SKILLS_DIR)/$(SKILL_NAME)

# Files and directories copied on install (excludes runtime state and user data)
SKILL_SRCS   := SKILL.md autoresearch assets references scripts agents \
                program.md.template example-program.opc.md

# ── tools ──────────────────────────────────────────────────────────────────────
VALIDATOR    := python3 /home/ares/.codex/skills/.system/skill-creator/scripts/quick_validate.py

# ── phony ──────────────────────────────────────────────────────────────────────
.PHONY: all validate smoke skill skill-reinstall skill-uninstall \
        autoresearch-status autoresearch-next help

# ── default ────────────────────────────────────────────────────────────────────
all: validate

# ── quality gates ──────────────────────────────────────────────────────────────
validate:
	$(VALIDATOR) .

smoke: validate
	@test -f SKILL.md                             || (printf 'MISS SKILL.md\n'                             && false)
	@test -f program.md                           || (printf 'MISS program.md\n'                           && false)
	@test -f references/opc-autoresearch.md       || (printf 'MISS references/opc-autoresearch.md\n'       && false)
	@test -f assets/templates/memory.md           || (printf 'MISS assets/templates/memory.md\n'           && false)
	@test -f assets/templates/pipeline.md         || (printf 'MISS assets/templates/pipeline.md\n'         && false)
	@test -f references/fraser-cottrell-system.md || (printf 'MISS references/fraser-cottrell-system.md\n' && false)
	@printf 'smoke: all checks passed\n'

# ── skill install ──────────────────────────────────────────────────────────────
# Deduplication policy: skip silently if the target directory already exists.
# Use skill-reinstall to overwrite, skill-uninstall to remove.
skill:
	@if [ -d "$(INSTALL_DIR)" ]; then \
		printf 'Already installed: %s\n' "$(INSTALL_DIR)"; \
		printf 'Run "make skill-reinstall" to overwrite or "make skill-uninstall" to remove.\n'; \
	else \
		mkdir -p "$(INSTALL_DIR)"; \
		for src in $(SKILL_SRCS); do \
			if [ -e "$$src" ]; then \
				cp -r "$$src" "$(INSTALL_DIR)/"; \
			fi; \
		done; \
		printf 'Installed: %s\n' "$(INSTALL_DIR)"; \
	fi

skill-reinstall: skill-uninstall skill

skill-uninstall:
	@if [ -d "$(INSTALL_DIR)" ]; then \
		rm -rf "$(INSTALL_DIR)"; \
		printf 'Removed: %s\n' "$(INSTALL_DIR)"; \
	else \
		printf 'Not installed: %s\n' "$(INSTALL_DIR)"; \
	fi

# ── autoresearch ───────────────────────────────────────────────────────────────
autoresearch-status:
	sh scripts/autoresearch-status.sh

autoresearch-next:
	sh scripts/autoresearch-next.sh

# ── help ───────────────────────────────────────────────────────────────────────
help:
	@printf '%-26s %s\n' 'Target' 'Description'
	@printf '%-26s %s\n' '──────' '───────────'
	@printf '%-26s %s\n' 'all (default)'          'Run validate'
	@printf '%-26s %s\n' 'validate'                'Lint SKILL.md with quick_validate.py'
	@printf '%-26s %s\n' 'smoke'                   'Validate + assert required files exist'
	@printf '%-26s %s\n' 'skill'                   'Install to $(INSTALL_DIR) (skip if exists)'
	@printf '%-26s %s\n' 'skill-reinstall'         'Uninstall then install fresh'
	@printf '%-26s %s\n' 'skill-uninstall'         'Remove $(INSTALL_DIR)'
	@printf '%-26s %s\n' 'autoresearch-status'     'Print current loop status snapshot'
	@printf '%-26s %s\n' 'autoresearch-next'       'Print next iteration brief'
	@printf '%-26s %s\n' 'help'                    'Show this help'
