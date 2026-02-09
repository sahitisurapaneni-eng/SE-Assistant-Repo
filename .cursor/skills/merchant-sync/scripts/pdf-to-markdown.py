#!/usr/bin/env python3
"""
Convert PDF files to markdown for analysis in Cursor Chat.
Works with any LLM by preprocessing PDFs to markdown format.

Usage:
    python3 pdf-to-markdown.py <pdf_path>
    python3 pdf-to-markdown.py --batch <directory>
    python3 pdf-to-markdown.py --tables-only <pdf_path>
    python3 pdf-to-markdown.py --help

Features:
    - Extracts text content with layout preservation
    - Converts tables to markdown format
    - Detects scanned PDFs (image-based)
    - Batch processing for multiple PDFs
    - Tables-only mode for focused extraction

Requirements:
    - pdfplumber (already installed: 0.11.7)
"""

import pdfplumber
import json
import sys
import argparse
from pathlib import Path
from typing import Dict, List, Optional


def detect_scanned(pdf_path: str, sample_pages: int = 3) -> bool:
    """
    Check if PDF is scanned (image-based) vs text-based.

    Args:
        pdf_path: Path to PDF file
        sample_pages: Number of pages to check (default: 3)

    Returns:
        True if PDF appears to be scanned, False if text-based
    """
    try:
        with pdfplumber.open(pdf_path) as pdf:
            total_pages = min(len(pdf.pages), sample_pages)
            total_text_length = 0

            for i in range(total_pages):
                text = pdf.pages[i].extract_text()
                if text:
                    total_text_length += len(text.strip())

            # If we got less than 50 chars per page on average, likely scanned
            avg_chars_per_page = total_text_length / total_pages if total_pages > 0 else 0
            return avg_chars_per_page < 50
    except Exception as e:
        print(f"⚠️  Error detecting PDF type: {e}", file=sys.stderr)
        return False


def format_table_as_markdown(table: List[List[str]]) -> str:
    """
    Convert a table (list of lists) to markdown table format.

    Args:
        table: Table data as list of lists (rows/columns)

    Returns:
        Markdown-formatted table string
    """
    if not table or len(table) < 1:
        return ""

    # Clean and normalize cell values
    def clean_cell(cell):
        if cell is None:
            return ""
        return str(cell).strip().replace("\n", " ")

    cleaned_table = [[clean_cell(cell) for cell in row] for row in table]

    # Determine column widths for alignment
    num_cols = max(len(row) for row in cleaned_table)
    col_widths = [0] * num_cols

    for row in cleaned_table:
        for i, cell in enumerate(row):
            if i < num_cols:
                col_widths[i] = max(col_widths[i], len(cell))

    # Build markdown table
    markdown_lines = []

    # Header row (first row)
    if cleaned_table:
        header = cleaned_table[0]
        # Pad header to match the maximum column count
        padded_header = header + [""] * (num_cols - len(header))
        header_line = "| " + " | ".join(
            padded_header[i].ljust(col_widths[i]) for i in range(num_cols)
        ) + " |"
        markdown_lines.append(header_line)

        # Separator line with minimum width to ensure valid markdown
        separator = "| " + " | ".join(
            "-" * max(col_widths[i], 3) for i in range(num_cols)
        ) + " |"
        markdown_lines.append(separator)

        # Data rows
        for row in cleaned_table[1:]:
            # Pad row to match column count
            padded_row = row + [""] * (num_cols - len(row))
            row_line = "| " + " | ".join(
                padded_row[i].ljust(col_widths[i]) for i in range(num_cols)
            ) + " |"
            markdown_lines.append(row_line)

    return "\n".join(markdown_lines)


def extract_page_content(page, include_text: bool = True) -> Dict[str, any]:
    """
    Extract content from a single page.

    Args:
        page: pdfplumber page object
        include_text: Whether to include text extraction (default: True)

    Returns:
        Dictionary with page content (text, tables, metadata)
    """
    content = {
        "page_num": page.page_number,
        "text": "",
        "tables": [],
        "has_tables": False
    }

    # Extract tables
    tables = page.extract_tables()
    if tables:
        content["has_tables"] = True
        for table in tables:
            if table and len(table) > 0:  # Skip empty tables
                markdown_table = format_table_as_markdown(table)
                if markdown_table:
                    content["tables"].append(markdown_table)

    # Extract text (unless tables-only mode)
    if include_text:
        text = page.extract_text()
        if text:
            content["text"] = text.strip()

    return content


def convert_pdf_to_markdown(pdf_path: str, tables_only: bool = False) -> Dict[str, any]:
    """
    Convert PDF to markdown format.

    Args:
        pdf_path: Path to PDF file
        tables_only: If True, only extract tables (skip text)

    Returns:
        Dictionary with markdown content and metadata
    """
    result = {
        "file_name": Path(pdf_path).name,
        "file_path": pdf_path,
        "success": True,
        "markdown": "",
        "metadata": {
            "total_pages": 0,
            "tables_found": 0,
            "is_scanned": False
        },
        "error": None
    }

    try:
        with pdfplumber.open(pdf_path) as pdf:
            result["metadata"]["total_pages"] = len(pdf.pages)

            markdown_parts = []
            markdown_parts.append(f"# {Path(pdf_path).stem}\n")
            markdown_parts.append(f"**Source:** `{Path(pdf_path).name}`  ")
            markdown_parts.append(f"**Pages:** {len(pdf.pages)}  ")

            # Extract content from each page
            all_tables = []
            page_contents = []

            for page in pdf.pages:
                page_content = extract_page_content(page, include_text=not tables_only)
                page_contents.append(page_content)

                if page_content["has_tables"]:
                    all_tables.extend(page_content["tables"])

            result["metadata"]["tables_found"] = len(all_tables)
            markdown_parts.append(f"**Tables:** {len(all_tables)}  \n")

            # Build markdown content
            if tables_only:
                # Tables-only mode: just extract tables
                markdown_parts.append("\n## Extracted Tables\n")
                for i, table in enumerate(all_tables, 1):
                    markdown_parts.append(f"\n### Table {i}\n")
                    markdown_parts.append(table)
                    markdown_parts.append("\n")
            else:
                # Full mode: include text and tables
                markdown_parts.append("\n---\n")

                for page_content in page_contents:
                    page_num = page_content["page_num"]
                    markdown_parts.append(f"\n## Page {page_num}\n")

                    # Add text content
                    if page_content["text"]:
                        markdown_parts.append(page_content["text"])
                        markdown_parts.append("\n")

                    # Add tables
                    if page_content["tables"]:
                        for i, table in enumerate(page_content["tables"], 1):
                            markdown_parts.append(f"\n**Table {i} on Page {page_num}:**\n")
                            markdown_parts.append(table)
                            markdown_parts.append("\n")

            result["markdown"] = "\n".join(markdown_parts)

    except Exception as e:
        result["success"] = False
        result["error"] = str(e)
        result["markdown"] = ""

    return result


def process_single_pdf(pdf_path: str, tables_only: bool = False) -> bool:
    """
    Process a single PDF file and save markdown output.

    Args:
        pdf_path: Path to PDF file
        tables_only: If True, only extract tables

    Returns:
        True if successful, False otherwise
    """
    pdf_file = Path(pdf_path)

    if not pdf_file.exists():
        print(f"❌ Error: File not found: {pdf_path}", file=sys.stderr)
        return False

    if pdf_file.suffix.lower() != '.pdf':
        print(f"❌ Error: Not a PDF file: {pdf_path}", file=sys.stderr)
        return False

    print(f"📄 Processing: {pdf_file.name}")

    # Check if scanned
    if detect_scanned(str(pdf_file)):
        print(f"\n⚠️  WARNING: {pdf_file.name} appears to be a scanned PDF (image-based)")
        print("   Recommendation: Upload directly to Cursor Chat (Claude models have OCR)")
        print("   Or: Use pytesseract for OCR support (future enhancement)\n")
        result = {
            "file_name": pdf_file.name,
            "success": False,
            "error": "Scanned PDF detected - minimal extractable text",
            "markdown": f"# {pdf_file.stem}\n\n**Note:** This appears to be a scanned PDF. For best results, upload directly to Cursor Chat with a Claude model (has built-in OCR)."
        }
    else:
        # Convert PDF
        result = convert_pdf_to_markdown(str(pdf_file), tables_only=tables_only)

    if result["success"] or result["markdown"]:
        # Write markdown file
        output_path = pdf_file.with_suffix('.md')
        output_path.write_text(result["markdown"], encoding='utf-8')

        # Print summary
        print(f"✅ Converted: {pdf_file.name} → {output_path.name}")
        if "metadata" in result:
            print(f"   Pages: {result['metadata'].get('total_pages', 'N/A')}")
            print(f"   Tables: {result['metadata'].get('tables_found', 'N/A')}")
        print(f"   Output: {output_path}")
        return True
    else:
        print(f"❌ Conversion failed: {result.get('error', 'Unknown error')}", file=sys.stderr)
        return False


def process_batch(directory: str, tables_only: bool = False) -> Dict[str, int]:
    """
    Process all PDFs in a directory.

    Args:
        directory: Path to directory containing PDFs
        tables_only: If True, only extract tables

    Returns:
        Dictionary with processing statistics
    """
    dir_path = Path(directory)

    if not dir_path.exists() or not dir_path.is_dir():
        print(f"❌ Error: Directory not found: {directory}", file=sys.stderr)
        return {"total": 0, "success": 0, "failed": 0}

    # Find all PDFs
    pdf_files = list(dir_path.glob("*.pdf"))

    if not pdf_files:
        print(f"⚠️  No PDF files found in: {directory}")
        return {"total": 0, "success": 0, "failed": 0}

    print(f"\n📁 Batch processing: {len(pdf_files)} PDFs in {directory}\n")

    stats = {"total": len(pdf_files), "success": 0, "failed": 0}

    for pdf_file in pdf_files:
        if process_single_pdf(str(pdf_file), tables_only=tables_only):
            stats["success"] += 1
        else:
            stats["failed"] += 1
        print()  # Blank line between files

    # Print summary
    print("=" * 60)
    print(f"Batch processing complete:")
    print(f"  Total: {stats['total']}")
    print(f"  Success: {stats['success']}")
    print(f"  Failed: {stats['failed']}")
    print("=" * 60)

    return stats


def main():
    parser = argparse.ArgumentParser(
        description="Convert PDF files to markdown for Cursor Chat analysis",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Convert single PDF
  python3 pdf-to-markdown.py merchants/Acme/raw-files/documents/sow.pdf

  # Batch process directory
  python3 pdf-to-markdown.py --batch merchants/Acme/raw-files/documents/

  # Extract only tables
  python3 pdf-to-markdown.py --tables-only merchants/Acme/raw-files/key-resources/pricing.pdf
"""
    )

    parser.add_argument(
        "path",
        nargs="?",
        help="Path to PDF file or directory (required unless --batch)"
    )

    parser.add_argument(
        "--batch",
        action="store_true",
        help="Batch process all PDFs in directory"
    )

    parser.add_argument(
        "--tables-only",
        action="store_true",
        help="Extract only tables, skip text content"
    )

    args = parser.parse_args()

    # Validate arguments
    if not args.path:
        parser.print_help()
        sys.exit(1)

    # Process based on mode
    if args.batch:
        stats = process_batch(args.path, tables_only=args.tables_only)
        sys.exit(0 if stats["failed"] == 0 else 1)
    else:
        success = process_single_pdf(args.path, tables_only=args.tables_only)
        sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()
