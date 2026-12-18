import { apiInitializer } from "discourse/lib/api";
import PeleInline from "../components/pele-inline.gjs";

const SELECTOR = "pre[data-code-wrap=mermaid] > code";
const SAMPLE = "flowchart LR\n  A --> B";

function decorate(element, helper) {
  if (!helper?.renderGlimmer) {
    return;
  }

  element.querySelectorAll(SELECTOR).forEach((code) => {
    const src = code.textContent;

    if (!src.trim()) {
      return;
    }

    const wrapper = document.createElement("div");
    wrapper.classList.add("pele-wrapper");
    wrapper.dataset.src = src;
    helper.renderGlimmer(wrapper, PeleInline, { src });
    code.parentElement.replaceWith(wrapper);
  });
}

// Quoting a selection converts its HTML back to markdown, which would turn
// the rendered SVG into stray label text. Map the wrapper back to its source.
const richEditorExtension = {
  nodeSpec: {
    pele_wrapper: {
      parseDOM: [
        {
          tag: "div.pele-wrapper[data-src]",
          node: "code_block",
          getAttrs: () => ({ params: "mermaid" }),
          getContent: (dom, schema) =>
            schema.nodes.code_block.create(
              null,
              schema.text(dom.dataset.src.replace(/\n$/, ""))
            ).content,
        },
      ],
    },
  },
};

export default apiInitializer((api) => {
  api.registerRichEditorExtension(richEditorExtension);

  api.addComposerToolbarPopupMenuOption({
    icon: "diagram-project",
    label: themePrefix("diagram"),
    action: (toolbarEvent) =>
      toolbarEvent.addText(`\n\`\`\`mermaid\n${SAMPLE}\n\`\`\`\n`),
  });

  api.decorateCookedElement(decorate);
  api.decorateChatMessage?.(decorate);
});
