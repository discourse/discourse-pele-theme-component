# frozen_string_literal: true

RSpec.describe "Pele diagrams" do
  before { upload_theme_component }

  it "renders a diagram that opens fullscreen" do
    post = Fabricate(:post, raw: <<~MD)
      ```mermaid
      flowchart LR
        A --> B --> C --> D --> E --> F --> G --> H --> I --> J --> K --> L
      ```
    MD

    visit(post.url)

    expect(page).to have_css("#post_1 .pele-wrapper .pele-diagram__canvas svg.pele")
    expect(page).to have_no_css("#post_1 .pele-zoom", visible: :all)

    find("#post_1 .pele-wrapper").hover
    find("#post_1 .pele-wrapper__fullscreen").click

    expect(page).to have_css(".pele-fullscreen .pele-diagram__canvas svg.pele")
    expect(page).to have_css(".pele-fullscreen .pele-zoom")
  end

  it "shows an error for invalid source" do
    post = Fabricate(:post, raw: <<~MD)
      ```mermaid
      flowchart LR
        A -
      ```
    MD

    visit(post.url)

    expect(page).to have_css("#post_1 .pele-diagram__error")

    find("#post_1 .pele-wrapper").hover
    expect(page).to have_no_css("#post_1 .pele-wrapper__fullscreen")
  end

  it "quotes the diagram source, not the rendered diagram" do
    post = Fabricate(:post, raw: <<~MD)
      Before

      ```mermaid
      flowchart LR
        A --> B
      ```
    MD

    sign_in(Fabricate(:user))
    visit(post.url)
    expect(page).to have_css("#post_1 .pele-wrapper svg.pele")

    select_all_content("#post_1 .cooked")
    find(".quote-button .insert-quote").click

    expect(PageObjects::Components::Composer.new).to have_value(
      %r{^Before\n\n```mermaid\nflowchart LR\n  A --> B\n```\n\[/quote\]},
    )
  end

  it "quotes the whole diagram source when the selection ends inside it" do
    post = Fabricate(:post, raw: <<~MD)
      Before

      ```mermaid
      flowchart LR
        A --> B
      ```
    MD

    sign_in(Fabricate(:user))
    visit(post.url)
    expect(page).to have_css("#post_1 .pele-wrapper svg.pele text")

    page.execute_script(<<~JS)
      const label = document.querySelector("#post_1 svg.pele text").firstChild;
      const range = document.createRange();
      range.setStart(document.querySelector("#post_1 .cooked p").firstChild, 0);
      range.setEnd(label, 1);
      getSelection().removeAllRanges();
      getSelection().addRange(range);
    JS
    find(".quote-button .insert-quote").click

    expect(PageObjects::Components::Composer.new).to have_value(
      %r{^Before\n\n```mermaid\nflowchart LR\n  A --> B\n```\n\[/quote\]},
    )
  end
end
