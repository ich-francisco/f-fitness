/// Textos centralizados da interface do F Fitness (pt-BR).
abstract final class AppStrings {
  static const String appName = 'F Fitness';

  // Geral
  static const String loading = 'Carregando...';
  static const String retry = 'Tentar novamente';
  static const String cancel = 'Cancelar';
  static const String confirm = 'Confirmar';
  static const String save = 'Salvar';
  static const String edit = 'Editar';
  static const String delete = 'Excluir';
  static const String back = 'Voltar';
  static const String close = 'Fechar';
  static const String ok = 'OK';
  static const String offlineBanner =
      'Você está sem internet. Suas alterações serão sincronizadas depois.';
  static const String genericError =
      'Ocorreu um erro inesperado. Tente novamente.';

  // Navegação
  static const String navHome = 'Início';
  static const String navLists = 'Fichas';
  static const String navTrain = 'Treinar';
  static const String navOverview = 'Resumo';
  static const String navProfile = 'Perfil';

  // Autenticação
  static const String loginTitle = 'Entrar';
  static const String loginSubtitle = 'Acesse suas fichas e acompanhe seus treinos';
  static const String registerTitle = 'Criar conta';
  static const String registerSubtitle = 'Comece a organizar seus treinos hoje';
  static const String forgotPasswordTitle = 'Recuperar senha';
  static const String forgotPasswordSubtitle =
      'Digite seu e-mail para receber as instruções de recuperação.';
  static const String emailLabel = 'E-mail';
  static const String emailHint = 'seu@email.com';
  static const String passwordLabel = 'Senha';
  static const String passwordHint = '••••••••';
  static const String fullNameLabel = 'Nome completo';
  static const String fullNameHint = 'Ex.: João Silva';
  static const String forgotPasswordLink = 'Esqueci a senha';
  static const String noAccountPrefix = 'Não tem conta? ';
  static const String createAccountLink = 'Criar conta';
  static const String hasAccountPrefix = 'Já tem conta? ';
  static const String signInLink = 'Entrar';
  static const String orDivider = 'ou';
  static const String continueWithGoogle = 'Continuar com Google';
  static const String continueWithApple = 'Continuar com Apple';
  static const String sendInstructions = 'Enviar instruções';
  static const String resetEmailSent =
      'Se o e-mail estiver cadastrado, enviaremos as instruções para redefinir sua senha.';

  // Validação
  static const String requiredField = 'Campo obrigatório';
  static const String invalidEmail = 'Digite um e-mail válido';
  static const String shortPassword = 'A senha deve ter pelo menos 6 caracteres';
  static const String weakNewPassword =
      'Use ao menos 8 caracteres, com letras e números';
  static const String longPassword = 'A senha deve ter no máximo 128 caracteres';
  static const String shortName = 'Digite seu nome completo';
  static const String longName = 'O nome deve ter no máximo 120 caracteres';

  // Home
  static const String greetingPrefix = 'Olá,';
  static const String daysTrained = 'Dias treinados';
  static const String streak = 'Sequência';
  static const String thisWeek = 'Esta semana';
  static const String quickTrain = 'Treinar';
  static const String quickEditLists = 'Editar ficha';
  static const String lastWorkout = 'Último treino';
  static const String noWorkoutsYet = 'Nenhum treino concluído ainda';

  // Listas de treino
  static const String workoutListsTitle = 'Minhas fichas';
  static const String newListTitle = 'Nova ficha';
  static const String editListTitle = 'Editar ficha';
  static const String emptyListsTitle = 'Nenhuma ficha criada';
  static const String emptyListsMessage =
      'Crie sua primeira ficha para montar seus exercícios e começar a treinar.';
  static const String createListButton = 'Criar ficha';

  // Treinar
  static const String trainingTitle = 'Treinar';
  static const String finishWorkout = 'Concluir lista';

  // Overview
  static const String overviewTitle = 'Overview';

  // Perfil
  static const String profileTitle = 'Perfil';
  static const String signOut = 'Sair da conta';
}
