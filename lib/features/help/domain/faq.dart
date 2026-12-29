class FaqItem {
  final String question;
  final String answer;

  const FaqItem(this.question, this.answer);
}

class FaqSection {
  final String title;
  final List<FaqItem> items;

  const FaqSection(this.title, this.items);
}

/// Perguntas frequentes. Os nomes de abas e botões precisam acompanhar a
/// interface.
const faqSections = [
  FaqSection('Planos e treinos', [
    FaqItem(
      'Como começo um plano?',
      'Na aba Planos, abra o plano e toque em "Ativar este plano", no fim da '
          'página. Ele começa no mesmo dia, e os treinos aparecem no Início e '
          'no Calendário.',
    ),
    FaqItem(
      'O que acontece se eu trocar de plano?',
      'O novo plano começa do zero: ao ativá-lo, os treinos concluídos, o '
          'tempo total e a sequência do plano anterior são apagados.',
    ),
    FaqItem(
      'Como marco um treino como concluído?',
      'Abra o treino no Calendário e toque em "Marcar como concluído". Se '
          'marcou sem querer, use "Desfazer conclusão" no mesmo lugar.',
    ),
    FaqItem(
      'Como descubro o ritmo de cada zona?',
      'Faça o teste de 3 km e informe seu tempo na aba Treino. O app calcula '
          'suas zonas e mostra o ritmo em cada treino.',
    ),
  ]),
  FaqSection('Lembrete', [
    FaqItem(
      'Como ativo o lembrete de treino?',
      'Na aba Perfil, ligue "Lembrete de treino" e escolha o horário.',
    ),
    FaqItem(
      'O lembrete não toca ou chega atrasado. O que faço?',
      'Nas configurações do celular, abra o Runner085 e confira se as '
          'notificações estão permitidas, se "Alarmes e lembretes" está '
          'ativado e se a economia de bateria está sem restrições. Em alguns '
          'aparelhos também é preciso ativar o início automático.',
    ),
  ]),
  FaqSection('Conta e dados', [
    FaqItem(
      'Se eu trocar de celular, perco meu progresso?',
      'Não. O plano, o progresso, as zonas e as preferências ficam na sua '
          'conta. Entre com o mesmo e-mail no outro aparelho.',
    ),
    FaqItem(
      'Como troco minha senha?',
      'Na tela de login, informe seu e-mail e toque em "Esqueci minha '
          'senha". Você recebe um link para criar uma nova.',
    ),
    FaqItem(
      'Como troco meu e-mail?',
      'Em Perfil > Configurações, toque em "Trocar e-mail". Enviamos um link '
          'para o novo endereço; depois de abri-lo, entre no app com ele. Seu '
          'plano e seu progresso continuam na conta.',
    ),
    FaqItem(
      'Como excluo minha conta?',
      'Em Perfil > Configurações, toque em "Excluir conta" e confirme com '
          'sua senha. A conta e todos os dados são apagados de vez.',
    ),
    FaqItem(
      'Como mudo de quilômetros para milhas?',
      'Em Perfil > Configurações, na opção "Unidade de distância".',
    ),
  ]),
];
