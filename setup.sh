#!/bin/bash

# DevPulse Setup Script
# Installs the DevPulse agent globally for Claude Code CLI

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

echo ""
echo -e "${CYAN}${BOLD}⚡ DevPulse Setup${NC}"
echo -e "${CYAN}Turn every commit into XP. Level up as you ship.${NC}"
echo ""

# ── Check dependencies ──────────────────────────────────────────────────────

echo -e "${BOLD}Checking dependencies...${NC}"

if ! command -v claude &> /dev/null; then
  echo -e "${RED}✗ Claude Code CLI not found.${NC}"
  echo "  Install it at: https://claude.ai/code"
  exit 1
fi
echo -e "${GREEN}✓ Claude Code CLI found${NC}"

if ! command -v git &> /dev/null; then
  echo -e "${RED}✗ git not found. Please install git first.${NC}"
  exit 1
fi
echo -e "${GREEN}✓ git found${NC}"

echo ""

# ── Install config files ─────────────────────────────────────────────────────

echo -e "${BOLD}Installing DevPulse agent files...${NC}"

# Create commands directory
mkdir -p ~/.claude/commands

# Install CLAUDE.md (skip if one already exists — don't overwrite user's config)
if [ -f ~/.claude/CLAUDE.md ]; then
  echo -e "${YELLOW}⚠ ~/.claude/CLAUDE.md already exists — skipping to avoid overwriting your config.${NC}"
  echo -e "  Manually merge the contents of ${BOLD}claude-config/CLAUDE.md${NC} if needed."
else
  cp claude-config/CLAUDE.md ~/.claude/CLAUDE.md
  echo -e "${GREEN}✓ Installed ~/.claude/CLAUDE.md${NC}"
fi

# Install slash commands
cp claude-config/commands/pulse-check.md ~/.claude/commands/pulse-check.md
echo -e "${GREEN}✓ Installed ~/.claude/commands/pulse-check.md${NC}"

cp claude-config/commands/weekly-recap.md ~/.claude/commands/weekly-recap.md
echo -e "${GREEN}✓ Installed ~/.claude/commands/weekly-recap.md${NC}"

cp claude-config/commands/monthly-recap.md ~/.claude/commands/monthly-recap.md
echo -e "${GREEN}✓ Installed ~/.claude/commands/monthly-recap.md${NC}"

echo ""

# ── Notion MCP check ─────────────────────────────────────────────────────────

echo -e "${BOLD}Checking Notion MCP...${NC}"

if claude mcp list 2>/dev/null | grep -q "notion"; then
  echo -e "${GREEN}✓ Notion MCP already configured${NC}"
else
  echo -e "${YELLOW}⚠ Notion MCP not found.${NC}"
  echo ""
  echo -e "  You need a Notion integration token to connect DevPulse to your workspace."
  echo -e "  Get one at: ${CYAN}https://notion.so/profile/integrations${NC}"
  echo ""
  echo -e "  Then run:"
  echo -e "  ${BOLD}claude mcp add notion -e OPENAPI_MCP_HEADERS='{\"Authorization\": \"Bearer YOUR_TOKEN\"}' -- npx -y @notionhq/notion-mcp-server${NC}"
  echo ""
fi

# ── Final instructions ────────────────────────────────────────────────────────

echo ""
echo -e "${GREEN}${BOLD}✓ DevPulse installed!${NC}"
echo ""
echo -e "${BOLD}Next steps:${NC}"
echo ""
echo -e "  1. Make sure your ${BOLD}Master Dev Log${NC} database exists in Notion"
echo -e "     (see README.md for the required columns)"
echo ""
echo -e "  2. Make sure your Notion integration is connected to that database"
echo -e "     (open the database → ... → Connections → add your integration)"
echo ""
echo -e "  3. Go to any project with git commits and run:"
echo -e "     ${CYAN}${BOLD}claude${NC}"
echo -e "     Then type: ${CYAN}${BOLD}/pulse-check${NC}"
echo ""
echo -e "  DevPulse will auto-create your Profile and Recaps databases on first run."
echo ""
echo -e "${CYAN}Happy shipping. Don't break your streak. ⚡${NC}"
echo ""
