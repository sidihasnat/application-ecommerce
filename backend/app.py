import hashlib

from flask import Flask, jsonify, request
from db import get_connection
from flask_cors import CORS

app = Flask(__name__)
CORS(app)


@app.route('/utilisateur/<int:id>', methods=['GET', 'POST'])
def get_utilisateur(id):
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM utilisateur WHERE id = %s", (id,))
    user = cursor.fetchone()
    cursor.close()
    conn.close()
    if user:
        return jsonify(user)
    else:
        return jsonify({'message': 'Utilisateur non trouvé'}), 404
@app.route('/utilisateur', methods=['POST'])
def get_utilisateur_auto():
    data = request.get_json()
    userId = data.get('id')

    if not userId:
        return jsonify({'message': 'ID manquant'}), 400
    conn = get_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM utilisateur WHERE id = %s", (userId,))
    user = cursor.fetchone()
    cursor.close()
    conn.close()
    if user:
        return jsonify(user)
    else:
        return jsonify({'message': 'Utilisateur non trouvé'}), 404
@app.route('/utilisateur/<int:id>', methods=['PUT'])
def modifier_utilisateur(id):
    data = request.get_json()
    nom = data.get('nom')
    email = data.get('email')
    mot_de_passe = data.get('mot_de_passe')
    date_naissance = data.get('date_naissance')
    if not any([nom, email, mot_de_passe, date_naissance]):
        return jsonify({'error': 'Aucun champ à modifier'}), 400
    fields = []
    values = []
    if nom:
        fields.append("nom = %s")
        values.append(nom)
    if email:
        fields.append("email = %s")
        values.append(email)
    if mot_de_passe:
        import hashlib
        mot_de_passe_hash = hashlib.sha256(mot_de_passe.encode()).hexdigest()
        fields.append("mot_de_passe = %s")
        values.append(mot_de_passe_hash)
    if date_naissance:
        fields.append("date_naissance = %s")
        values.append(date_naissance)
    query = f"UPDATE utilisateur SET {', '.join(fields)} WHERE id = %s"
    values.append(id)
    try:
        conn = get_connection()
        cursor = conn.cursor()
        cursor.execute(query, tuple(values))
        conn.commit()
        cursor.close()
        conn.close()
        return jsonify({'message': 'Utilisateur mis à jour avec succès'}), 200
    except Exception as e:
        return jsonify({'error': str(e)}), 500
if __name__ == '__main__':
    app.run(debug=True)