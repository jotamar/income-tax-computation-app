from flask import Flask, request, jsonify
from flask_cors import CORS
import fitz  # PyMuPDF
import re

app = Flask(__name__)
CORS(app, resources={r"/*": {"origins": "*"}})


def extract_text_from_pdf(file_stream):
    text = ""
    pdf = fitz.open(stream=file_stream.read(), filetype="pdf")
    for page in pdf:
        text += page.get_text("text")
        text += "\n\n"
    return text


def find_value(pattern, text, default=""):
    match = re.search(pattern, text, re.IGNORECASE | re.DOTALL)
    return match.group(1).strip() if match else default


def parse_amount(value):
    try:
        return float(value.replace(",", "").strip())
    except:
        return 0.0


def parse_itr_data(text):
    data = {
        "name": "",
        "fatherName": "",
        "pan": "",
        "dob": "",
        "ay": "",
        "businessNature": "PROFESSION",
        "businessIncome": 0,
        "otherIncome": 0,
        "deduction80c": 0,
        "tds": 0,
    }

    pan_match = re.search(r"\b[A-Z]{5}[0-9]{4}[A-Z]\b", text)
    if pan_match:
        data["pan"] = pan_match.group(0)

    dob_match = re.search(r"\b\d{2}/\d{2}/\d{4}\b", text)
    if dob_match:
        data["dob"] = dob_match.group(0)

    ay_match = re.search(r"\b20\d{2}-\d{2}\b", text)
    if ay_match:
        data["ay"] = ay_match.group(0)

    name = find_value(r"Name\s+([A-Z ]{3,})", text)
    if not name:
        first_name = find_value(r"First Name\s+([A-Z]+)", text)
        last_name = find_value(r"Last Name\s+([A-Z]+)", text)
        name = f"{first_name} {last_name}".strip()

    data["name"] = name.strip()

    if "44ADA" in text.upper():
        data["businessNature"] = "PROFESSION U/S 44ADA"
    elif "44AD" in text.upper():
        data["businessNature"] = "BUSINESS U/S 44AD"

    presumptive_patterns = [
        r"62ii.*?([\d,]+\.\d{2}|[\d,]+)",
        r"Presumptive Income.*?([\d,]+\.\d{2}|[\d,]+)",
        r"44ADA.*?([\d,]+\.\d{2}|[\d,]+)",
    ]

    for pattern in presumptive_patterns:
        value = find_value(pattern, text)
        if value:
            data["businessIncome"] = parse_amount(value)
            break

    if data["businessIncome"] == 0:
        all_amounts = re.findall(r"\b\d{1,3}(?:,\d{3})+(?:\.\d{2})?\b", text)
        if all_amounts:
            big_values = [parse_amount(v) for v in all_amounts if parse_amount(v) > 100000]
            if big_values:
                data["businessIncome"] = max(big_values)

    return data


@app.route("/", methods=["GET"])
def home():
    return jsonify({"message": "ITR PDF Parser Backend Running"})


@app.route("/parse-pdf", methods=["POST", "OPTIONS"])
def parse_pdf():
    if request.method == "OPTIONS":
        return jsonify({"ok": True}), 200

    if "file" not in request.files:
        return jsonify({"success": False, "error": "No file uploaded"}), 400

    file = request.files["file"]

    try:
        text = extract_text_from_pdf(file)

        if not text.strip():
            return jsonify({
                "success": False,
                "error": "No readable text found in PDF"
            }), 400

        parsed = parse_itr_data(text)

        return jsonify({
            "success": True,
            "parsedData": parsed,
            "rawTextPreview": text[:3000]
        })
    except Exception as e:
        return jsonify({"success": False, "error": str(e)}), 500


if __name__ == "__main__":
    app.run(debug=True, host="localhost", port=5000)