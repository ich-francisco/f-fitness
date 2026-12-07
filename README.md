# F Fitness

Aplicativo multiplataforma (Web, Android, iOS e Desktop) desenvolvido em **Flutter** para criação de fichas personalizadas, execução de treinos e acompanhamento mensal de evolução.

## Arquitetura e Stack

- **Arquitetura:** Feature-First + Clean Architecture (`domain`, `data`, `presentation`)
- **Gerenciamento de Estado & Rotas:** `flutter_riverpod` + `go_router` (com guarda de autenticação)
- **Backend & Autenticação:** Firebase Authentication (E-mail/Senha, Google e Apple) + Cloud Firestore
- **Offline-First:** Cache local reativo com `hive_ce` e fila de sincronização automática ao retomar conectividade (`connectivity_plus`)

## Configuração Local (Segurança)

Nenhuma chave ou credencial do Firebase é versionada no repositório. As opções são injetadas em tempo de compilação via `--dart-define-from-file`.

1. Instale as dependências:
   ```bash
   flutter pub get
   ```
2. Copie o template de configuração e preencha com os dados do seu projeto Firebase:
   ```bash
   cp dart_defines.example.json dart_defines.json
   ```
   *(Para Android/iOS nativos, adicione também seus arquivos locais `android/app/google-services.json` e `ios/Runner/GoogleService-Info.plist`, já ignorados pelo `.gitignore`).*

3. Execute o projeto (Web / Chrome):
   ```bash
   flutter run -d chrome --dart-define-from-file=dart_defines.json
   ```
   *(No VS Code, a configuração em `.vscode/launch.json` já injeta `dart_defines.json` automaticamente ao iniciar pelo F5).*

4. Gere o build de produção do site (Flutter Web):
   ```bash
   flutter build web --release --dart-define-from-file=dart_defines.json
   ```

## Banco de Dados e Regras de Segurança

As regras de segurança do Cloud Firestore e o script idempotente de seed do catálogo de exercícios ficam em [`firebase/`](./firebase/seed/README.md).

## Qualidade e Testes

```bash
flutter analyze
flutter test
```
