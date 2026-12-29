import asyncio
import html
import os
import re
import sys
import time

from telethon import Button, TelegramClient
from telethon.sessions import MemorySession


def normalize_bullet(line):
    match = re.match(r"^([ \t]*)[-*+]\s+(.*)$", line.rstrip())
    if not match:
        return line.rstrip()
    indent = "  " if len(match.group(1).expandtabs(2)) >= 2 else ""
    return f"{indent}\u2022 {match.group(2)}"


def parse_line(raw_line):
    stripped = raw_line.rstrip()
    heading = re.match(r"^(#{1,6})\s+(.*)$", stripped)
    if heading:
        text = heading.group(2).strip()
        return text, text, len(heading.group(1))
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
    return "".join(rendered), plain, 0


def parse_sections(title, raw_lines):
    intro = []
    sections = []
    current_heading = None
    current_items = []
    started = False
    in_code = False
    code_lines = []

    def flush_section():
        if current_heading is not None and current_items:
            sections.append((current_heading, list(current_items)))

    def append_item(item):
        if current_heading is None:
            intro.append(item)
        else:
            current_items.append(item)

    for raw in raw_lines:
        stripped = raw.strip()
        if stripped.startswith("```"):
            if in_code:
                code_text = "\n".join(code_lines)
                if code_text.strip():
                    append_item((f"<pre>{html.escape(code_text)}</pre>", code_text, True))
                code_lines = []
                in_code = False
            else:
                in_code = True
                started = True
            continue
        if in_code:
            code_lines.append(raw.rstrip())
            continue
        if re.fullmatch(r"[-*_]{3,}", stripped):
            if started and (intro or sections or current_items):
                break
            continue

        html_line, plain_line, level = parse_line(raw)
        if not started:
            if not plain_line.strip():
                continue
            if level > 0 and (level == 1 or plain_line.strip() == title):
                started = True
                continue
        started = True

        if level > 0:
            flush_section()
            current_heading = plain_line.strip()
            current_items = []
            continue
        if not plain_line.strip():
            continue
        append_item((html_line, plain_line, False))

    if in_code and code_lines:
        code_text = "\n".join(code_lines)
        if code_text.strip():
            append_item((f"<pre>{html.escape(code_text)}</pre>", code_text, True))

    flush_section()
    return intro, sections


def build_caption(title, label_name, label_val, build_time, raw_lines, link_url):
    meta_plain = []
    meta_html = []
    if label_name and label_val:
        meta_plain.append(f"\u2022 {label_name}: {label_val}")
        meta_html.append(f"\u2022 {html.escape(label_name)}: <code>{html.escape(label_val)}</code>")
    meta_plain.append(f"\u2022 Build Time: {build_time}")
    meta_html.append(f"\u2022 Build Time: <code>{html.escape(build_time)}</code>")
    header_plain = title + "\n" + "\n".join(meta_plain)
    header_html = (
        f"<b>{html.escape(title)}</b>\n"
        f"<blockquote>" + "\n".join(meta_html) + "</blockquote>"
    )
    footer_plain = "\n\nFull Changelog"
    footer_html = f'\n\n<a href="{html.escape(link_url, quote=True)}">Full Changelog</a>'
    limit = 1024 - len(footer_plain)

    intro, sections = parse_sections(title, raw_lines)
    blocks = [header_html]
    total_plain = len(header_plain)
    truncated = False

    if intro:
        has_bullet = any(plain.lstrip().startswith("\u2022 ") for _, plain, is_code in intro if not is_code)
        all_plain = all(not is_code for _, _, is_code in intro)
        wrap_intro = has_bullet and all_plain and not sections
        intro_html = []
        for html_line, plain_line, _ in intro:
            add = len(plain_line) + (1 if intro_html else 2)
            if total_plain + add > limit:
                truncated = True
                break
            intro_html.append(html_line)
            total_plain += add
        if intro_html:
            joined = "\n".join(intro_html)
            blocks.append(f"<blockquote>{joined}</blockquote>" if wrap_intro else joined)

    if not truncated:
        for heading, items in sections:
            head_cost = len(heading) + 3
            fitted = []
            for html_line, plain_line, is_code in items:
                line_cost = len(plain_line) + 1
                cost = (head_cost + line_cost) if not fitted else line_cost
                if total_plain + cost > limit:
                    truncated = True
                    break
                fitted.append((html_line, is_code))
                total_plain += cost
            if fitted:
                parts = [f"<b>{html.escape(heading)}</b>"]
                quote_buf = []
                for html_line, is_code in fitted:
                    if is_code:
                        if quote_buf:
                            parts.append("<blockquote>" + "\n".join(quote_buf) + "</blockquote>")
                            quote_buf = []
                        parts.append(html_line)
                    else:
                        quote_buf.append(html_line)
                if quote_buf:
                    parts.append("<blockquote>" + "\n".join(quote_buf) + "</blockquote>")
                blocks.append("\n".join(parts))
            if truncated:
                break

    caption = "\n\n".join(blocks).rstrip()
    if truncated:
        caption += footer_html
    return caption


def parse_chat_id(raw_chat_id):
    value = raw_chat_id.strip()
    if re.fullmatch(r"-?\d+", value):
        return int(value)
    return value


async def upload_release():
    build_mode = os.environ.get("BUILD_MODE", "release").strip().lower()
    bot_token = os.environ.get("BOT_TOKEN", "").strip()
    if build_mode == "release":
        chat_id = os.environ.get("MAIN_BUILDS", "").strip() or os.environ.get("CHAT_ID", "").strip()
    else:
        chat_id = os.environ.get("TEST_BUILDS", "").strip()
    api_id_raw = os.environ.get("API_ID", "").strip()
    api_hash = os.environ.get("API_HASH", "").strip()

    if not bot_token or not chat_id or not api_id_raw or not api_hash:
        target = "MAIN_BUILDS" if build_mode == "release" else "TEST_BUILDS"
        print(f"Telegram secrets missing for {target}; skipping upload")
        return 0

    api_id = int(api_id_raw)
    chat_target = parse_chat_id(chat_id)

    repo_url = f"{os.environ['SERVER_URL']}/{os.environ['REPO_SLUG']}"
    logs_url = f"{repo_url}/actions/runs/{os.environ['RUN_ID']}"
    banner_path = os.environ.get("BANNER_PATH", ".github/resources/banner.png")

    start_ts = os.environ.get("BUILD_START_TS", "")
    if start_ts.isdigit():
        secs = max(0, int(time.time()) - int(start_ts))
        duration = f"{secs // 60}m {secs % 60}s"
    else:
        duration = "n/a"

    if build_mode == "release":
        if not os.path.isfile(banner_path):
            print(f"Missing banner file: {banner_path}", file=sys.stderr)
            return 1
        tag_name = os.environ["RELEASE_TAG"]
        title = os.environ["RELEASE_TITLE"]
        link_url = f"{repo_url}/releases/tag/{tag_name}"
        label_name = None
        label_val = None
        changelog_path = os.environ.get("CHANGELOG_PATH", "CHANGELOG.md")
        if os.path.isfile(changelog_path):
            with open(changelog_path, "r", encoding="utf-8") as f:
                raw_lines = f.read().splitlines()
        else:
            raw_lines = []
        buttons = [
            [Button.url("Download", link_url)],
            [Button.url("Logs", logs_url), Button.url("Repo", repo_url)],
        ]
    else:
        test_files = [
            p.strip()
            for p in os.environ.get("TEST_FILES", "").splitlines()
            if p.strip()
        ]
        if not test_files:
            print("No TEST_FILES specified for test build upload", file=sys.stderr)
            return 1
        missing = [p for p in test_files if not os.path.isfile(p)]
        if missing:
            print(f"Missing test build file(s): {', '.join(missing)}", file=sys.stderr)
            return 1
        title = os.environ.get("ARTIFACT_NAME", "").strip() or "Artifact Build"
        label_name = "Branch"
        label_val = os.environ.get("BRANCH_NAME", "").strip() or "artifact"
        link_url = logs_url
        raw_lines = [f"- Artifact build completed on `{label_val}`."]
        buttons = [
            [Button.url("Logs", logs_url), Button.url("Repo", repo_url)],
        ]

    caption = build_caption(
        title,
        label_name,
        label_val,
        duration,
        raw_lines,
        link_url,
    )

    client = TelegramClient(MemorySession(), api_id, api_hash)
    await client.start(bot_token=bot_token)
    try:
        if build_mode == "release":
            msg = await client.send_file(
                chat_target,
                banner_path,
                caption=caption,
                parse_mode="html",
                force_document=False,
                buttons=buttons,
            )
            print(f"Uploaded message_id: {msg.id}")
        else:
            msg = await client.send_file(
                chat_target,
                test_files[0],
                caption=caption,
                parse_mode="html",
                force_document=True,
                buttons=buttons,
            )
            print(f"Uploaded message_id: {msg.id}")
            for extra in test_files[1:]:
                extra_msg = await client.send_file(
                    chat_target,
                    extra,
                    force_document=True,
                )
                print(f"Uploaded message_id: {extra_msg.id}")
    finally:
        await client.disconnect()
    return 0


def main():
    return asyncio.run(upload_release())


if __name__ == "__main__":
    sys.exit(main())
