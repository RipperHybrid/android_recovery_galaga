import asyncio
import html
import os
import re
import sys
import time

from telethon import Button, TelegramClient
from telethon.sessions import MemorySession


def normalize_bullet(line):
    match = re.match(r"^([ \t]*)[-*]\s+(.*)$", line.rstrip())
    if not match:
        return line.rstrip()
    indent = "  " if len(match.group(1).expandtabs(2)) >= 2 else ""
    return f"{indent}- {match.group(2)}"


def format_html_line(raw_line):
    stripped = raw_line.rstrip()
    heading = re.match(r"^#{1,6}\s+(.*)$", stripped)
    if heading:
        text = heading.group(1).strip()
        return f"<b>{html.escape(text)}</b>", text
    line = normalize_bullet(stripped)
    plain = re.sub(r"\[([^\]]+)\]\((https?://[^)]+)\)", r"\1", line)
    plain = re.sub(r"\*\*([^*]+)\*\*", r"\1", plain).replace("`", "")
    parts = re.split(r"(`[^`]+`|\[[^\]]+\]\(https?://[^)]+\))", line)
    rendered = []
    for part in parts:
        if part.startswith("`") and part.endswith("`") and len(part) >= 2:
            rendered.append(f"<code>{html.escape(part[1:-1])}</code>")
            continue
        link_match = re.fullmatch(r"\[([^\]]+)\]\((https?://[^)]+)\)", part)
        if link_match:
            label = html.escape(link_match.group(1))
            href = html.escape(link_match.group(2), quote=True)
            rendered.append(f'<a href="{href}">{label}</a>')
            continue
        escaped = html.escape(part)
        escaped = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", escaped)
        rendered.append(escaped)
    return "".join(rendered), plain


def build_caption(title, tag_name, duration, raw_lines, release_url):
    header_plain = f"{title}\nTag: {tag_name} | Duration: {duration}\n"
    header_html = (
        f"<b>{html.escape(title)}</b>\n"
        f"Tag: <code>{html.escape(tag_name)}</code> | Duration: {duration}\n"
    )
    footer_plain = "\n\nFull Changelog"
    footer_html = f'\n\n<a href="{html.escape(release_url, quote=True)}">Full Changelog</a>'
    limit = 1024 - len(footer_plain)

    out_lines = []
    total_plain = len(header_plain)
    truncated = False
    for raw in raw_lines:
        html_line, plain_line = format_html_line(raw)
        if not out_lines and (plain_line.strip() == title or not plain_line.strip()):
            continue
        add = len(plain_line) + 1
        if total_plain + add > limit:
            truncated = True
            break
        out_lines.append(html_line)
        total_plain += add

    while truncated and out_lines and (
        not out_lines[-1].strip() or re.fullmatch(r"<b>[^<]+</b>", out_lines[-1])
    ):
        out_lines.pop()

    caption = (header_html + "\n" + "\n".join(out_lines)).rstrip()
    if truncated:
        caption += footer_html
    return caption


def parse_chat_id(raw_chat_id):
    value = raw_chat_id.strip()
    if re.fullmatch(r"-?\d+", value):
        return int(value)
    return value


async def upload_release():
    bot_token = os.environ.get("BOT_TOKEN", "").strip()
    chat_id = os.environ.get("CHAT_ID", "").strip()
    api_id_raw = os.environ.get("API_ID", "").strip()
    api_hash = os.environ.get("API_HASH", "").strip()

    if not bot_token or not chat_id or not api_id_raw or not api_hash:
        print("Telegram secrets missing; skipping upload")
        return 0

    api_id = int(api_id_raw)
    chat_target = parse_chat_id(chat_id)

    repo_url = f"{os.environ['SERVER_URL']}/{os.environ['REPO_SLUG']}"
    tag_name = os.environ["RELEASE_TAG"]
    title = os.environ["RELEASE_TITLE"]
    banner_path = os.environ.get("BANNER_PATH", ".github/resources/banner.png")
    release_url = f"{repo_url}/releases/tag/{tag_name}"
    logs_url = f"{repo_url}/actions/runs/{os.environ['RUN_ID']}"

    if not os.path.isfile(banner_path):
        print(f"Missing banner file: {banner_path}", file=sys.stderr)
        return 1

    start_ts = os.environ.get("BUILD_START_TS", "")
    if start_ts.isdigit():
        secs = max(0, int(time.time()) - int(start_ts))
        duration = f"{secs // 60}m {secs % 60}s"
    else:
        duration = "n/a"

    changelog_path = os.environ.get("CHANGELOG_PATH", "CHANGELOG.md")
    with open(changelog_path, "r", encoding="utf-8") as f:
        raw_lines = f.read().splitlines()

    caption = build_caption(
        title,
        tag_name,
        duration,
        raw_lines,
        release_url,
    )
    buttons = [
        [Button.url("Download", release_url)],
        [Button.url("Logs", logs_url), Button.url("Repo", repo_url)],
    ]

    client = TelegramClient(MemorySession(), api_id, api_hash)
    await client.start(bot_token=bot_token)
    try:
        msg = await client.send_file(
            chat_target,
            banner_path,
            caption=caption,
            parse_mode="html",
            force_document=False,
            buttons=buttons,
        )
        print(f"Uploaded message_id: {msg.id}")
    finally:
        await client.disconnect()
    return 0


def main():
    return asyncio.run(upload_release())


if __name__ == "__main__":
    sys.exit(main())
