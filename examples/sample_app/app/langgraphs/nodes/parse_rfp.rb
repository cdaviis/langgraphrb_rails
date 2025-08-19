# frozen_string_literal: true

class Nodes::ParseRfp < LangGraphRB::Node
  def call(context:, state:)
    # Minimal: just read the file contents
    rfp = Attachment.find(context["rfp_id"])
    text = File.read(Rails.root.join(rfp.file)) rescue "Sample RFP text"
    ok state: state.merge("rfp_text" => text)
  end
end
