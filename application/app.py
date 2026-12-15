import os
from flask import Flask, render_template, request, redirect, url_for
from flask_sqlalchemy import SQLAlchemy

app = Flask(__name__)

app.config["SQLALCHEMY_DATABASE_URI"] = os.getenv(
    "DATABASE_URL",
    "sqlite:///employees.db"
)

app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False

db = SQLAlchemy(app)
app.config["SQLALCHEMY_ENGINE_OPTIONS"] = {
    "pool_pre_ping": True,
    "pool_recycle": 300
}

class Employee(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    department = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(150), nullable=False)


@app.route("/")
def index():
    employees = Employee.query.order_by(Employee.id).all()
    return render_template("index.html", employees=employees)


@app.route("/add", methods=["POST"])
def add():
    employee = Employee(
        name=request.form["name"],
        department=request.form["department"],
        email=request.form["email"]
    )

    db.session.add(employee)
    db.session.commit()

    return redirect(url_for("index"))


@app.route("/update/<int:id>", methods=["POST"])
def update(id):
    employee = db.get_or_404(Employee, id)

    employee.name = request.form["name"]
    employee.department = request.form["department"]
    employee.email = request.form["email"]

    db.session.commit()

    return redirect(url_for("index"))


@app.route("/delete/<int:id>", methods=["POST"])
def delete(id):
    employee = db.get_or_404(Employee, id)

    db.session.delete(employee)
    db.session.commit()

    return redirect(url_for("index"))


@app.route("/health")
def health():
    return {"status": "healthy"}, 200


with app.app_context():
    db.create_all()


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000)