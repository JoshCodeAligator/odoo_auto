from flask import Flask, request, jsonify

app = Flask(__name__)

@app.route("/predict_demand", methods=["POST"])
def predict():
    sales = request.json.get("sales", [])
    prediction = sum(sales) * 1.2
    return jsonify({"prediction": prediction})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
