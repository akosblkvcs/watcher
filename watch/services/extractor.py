"""HTML text extraction via CSS and XPath selectors."""

from typing import Any

from lxml import html

from watch.models import Target


def extract_texts(html_text: str, selector_type: str, selector: str) -> list[str]:
    """Extract node texts from HTML using XPath or CSS selectors."""
    doc = html.fromstring(html_text)
    nodes: list[Any] = []

    if selector_type == Target.SelectorType.CSS.value:
        nodes = doc.cssselect(selector)
    elif selector_type == Target.SelectorType.XPATH.value:
        found = doc.xpath(selector)
        nodes = list(found) if isinstance(found, list | tuple) else [found]
    else:
        raise ValueError(f"Unsupported selector_type: {selector_type}")

    texts = [_node_text(n) for n in nodes]

    return [stripped for t in texts if (stripped := t.strip())]


def _node_text(node: object) -> str:
    """Extract string content from a parsed lxml node."""
    if isinstance(node, str):
        return node

    text_content = getattr(node, "text_content", None)

    if callable(text_content):
        return str(text_content())

    return str(node)
