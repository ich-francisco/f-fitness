# F Fitness — Banco de dados (Fase 0)

## Estrutura do Firestore

```text
exercise/{exerciseId}               catálogo global (name, muscle_group, muscle) — só leitura no app
user/{uid}                          name, email, photoUrl, provider, createdAt
user/{uid}/workout_lists/{listId}   fichas de treino
user/{uid}/sessions/{sessionId}     treinos concluídos
```

A senha **não** fica no Firestore: ela é gerenciada pelo Firebase Authentication.

## Passo a passo

Rode todos os comandos a partir da pasta `firebase/`.

1. **Projeto:** copie `.firebaserc.example` para `.firebaserc` e troque `SEU-PROJECT-ID` pelo id do seu projeto Firebase.
2. **Login no CLI:** `firebase login`
3. **Publicar regras e índices:**
   ```powershell
   firebase deploy --only firestore:rules,firestore:indexes
   ```
4. **Chave da conta de serviço:** Console Firebase → ⚙️ Configurações do projeto → Contas de serviço →
   *Gerar nova chave privada*. Salve como `firebase/seed/service-account.json` (já está no `.gitignore`).
5. **Instalar dependências do seed:**
   ```powershell
   cd seed
   npm install
   ```
6. **Validar o catálogo (offline):** `npm run validate`
7. **Simular o envio:** `npm run seed:dry` (mostra o que será criado ou atualizado, sem gravar nada)
8. **Enviar:** `npm run seed`

## Checklist de validação

- [ ] Coleção `exercise` com **139** documentos (13 grupos musculares).
- [ ] Documentos têm só `name`, `muscle_group` e `muscle` (sem `mucle`).
- [ ] Ids legíveis (ex.: `elevacao-lateral-com-halteres`).
- [ ] Em **Firestore → Regras**, as regras publicadas aparecem com a data de hoje.
- [ ] No **Rules Playground** do Console:
  - `get /exercise/supino-reto-com-barra` **autenticado** → permitido
  - `get /exercise/supino-reto-com-barra` **sem autenticação** → negado
  - `create /exercise/teste` autenticado → negado
  - `get /user/UID_A` autenticado como `UID_A` → permitido / como `UID_B` → negado
- [ ] Documentos que você já criou em `user/` **não** devem ter o campo `password`. As regras
      recusam gravações com campos fora de `name, email, photoUrl, provider, createdAt`.

Rodar o seed de novo é seguro: ele não duplica nada.
