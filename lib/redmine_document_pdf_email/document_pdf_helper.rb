# frozen_string_literal: true

module RedmineDocumentPdfEmail
  module DocumentPdfHelper
    include Redmine::I18n
    include ActionView::Helpers::NumberHelper
    include ActionView::Helpers::TextHelper
    include ApplicationHelper

    # Returns a PDF string of a single document
    def document_to_pdf(document, project)
      pdf = Redmine::Export::PDF::ITCPDF.new(current_language)
      pdf.set_title("#{project.name} - #{document.title}")
      pdf.alias_nb_pages
      pdf.footer_date = format_date(User.current.today)
      pdf.add_page

      # Header with project and document title
      pdf.SetFontStyle('B', 16)
      pdf.RDMMultiCell(190, 8, document.title)
      pdf.ln(2)

      # Category and date
      pdf.SetFontStyle('', 10)
      pdf.set_text_color(100, 100, 100)
      pdf.RDMMultiCell(190, 5, "#{document.category.name} | #{format_date(document.created_on)}")
      pdf.set_text_color(0, 0, 0)
      pdf.ln(4)

      # Separator line
      pdf.SetDrawColor(200, 200, 200)
      pdf.Line(pdf.get_x, pdf.get_y, pdf.get_x + 190, pdf.get_y)
      pdf.ln(6)

      # Custom fields if any
      if document.custom_field_values.any?
        pdf.SetFontStyle('B', 11)
        pdf.RDMCell(190, 5, l(:label_custom_field_plural), 0, 1)
        pdf.ln(2)
        pdf.SetFontStyle('', 9)
        document.custom_field_values.each do |cfv|
          next if cfv.value.blank?
          pdf.RDMCell(60, 5, "#{cfv.custom_field.name}:")
          pdf.RDMCell(130, 5, cfv.value.to_s, 0, 1)
        end
        pdf.ln(4)
      end

      # Description
      if document.description.present?
        pdf.SetFontStyle('B', 11)
        pdf.RDMCell(190, 5, l(:field_description), 0, 1)
        pdf.ln(2)
        pdf.set_image_scale(1.6)
        pdf.SetFontStyle('', 9)

        text = textilizable(document, :description,
          :only_path => false,
          :edit_section_links => false,
          :headings => false,
          :inline_attachments => false
        )
        pdf.RDMwriteFormattedCell(190, 5, '', '', text, document.attachments, 0)
        pdf.ln(6)
      end

      # Attachments
      if document.attachments.any?
        pdf.SetFontStyle('B', 11)
        pdf.RDMCell(190, 5, l(:label_attachment_plural), "B")
        pdf.ln(4)

        document.attachments.each do |attachment|
          pdf.SetFontStyle('', 9)
          pdf.RDMCell(80, 5, attachment.filename)
          pdf.RDMCell(30, 5, number_to_human_size(attachment.filesize), 0, 0, "R")
          pdf.RDMCell(30, 5, format_date(attachment.created_on), 0, 0, "R")
          pdf.RDMCell(50, 5, attachment.author.name, 0, 0, "R")
          pdf.ln
        end
      end

      pdf.output
    end
  end
end
