# Respostas dos formulários da Play Console

Ficam em **Política > Conteúdo do app**. Valem para a versão atual. Se o app
passar a coletar algo novo (GPS, por exemplo), revise este arquivo e a política
de privacidade. Os nomes no console podem variar um pouco.

## Segurança dos dados

### Perguntas gerais

| Pergunta | Resposta |
|---|---|
| O app coleta ou compartilha dados do usuário? | **Sim** |
| Os dados são criptografados em trânsito? | **Sim** |
| Como os usuários criam conta? | **Nome de usuário e senha** (o usuário é o e-mail) |
| Link para excluir a conta | https://runner085.web.app/excluir-conta |
| O usuário pode pedir a exclusão dos dados? | **Sim** |

### Tipos de dados

Em todos: **coletado: sim**, **compartilhado: não**, **processado de forma
temporária: não**. O Firebase recebe os dados como prestador de serviço, e o
Google não considera isso compartilhamento.

| Tipo | O que é no app | Obrigatório? | Finalidades |
|---|---|---|---|
| Informações pessoais > **Nome** | Nome do cadastro | Obrigatório | Funcionalidade do app; Gerenciamento da conta |
| Informações pessoais > **Endereço de e-mail** | Login e recuperação de acesso | Obrigatório | Funcionalidade do app; Gerenciamento da conta |
| Informações pessoais > **IDs de usuário** | Código da conta no Firebase | Obrigatório | Funcionalidade do app; Gerenciamento da conta |
| Saúde e fitness > **Informações de fitness** | Nível, objetivo, plano, treinos concluídos e teste de 3 km | Obrigatório | Funcionalidade do app; Personalização |
| Atividade no app > **Interações com o app** | Registro de que o app foi aberto (Crashlytics) | Obrigatório | Análise |
| Atividade no app > **Outro conteúdo gerado pelo usuário** | Mensagens enviadas pela Ajuda | Opcional | Funcionalidade do app; Análise |
| Atividade no app > **Outras ações** | Preferências: unidade, frequência, tema e lembrete | Opcional | Funcionalidade do app; Personalização |
| Informações e desempenho do app > **Registros de falhas** | Relatórios do Crashlytics | Obrigatório | Análise |
| Informações e desempenho do app > **Diagnóstico** | Modelo, sistema e estado do aparelho junto com a falha | Obrigatório | Análise |
| IDs do dispositivo ou outros > **IDs do dispositivo ou outros** | Código de instalação do Firebase | Obrigatório | Análise |

"Obrigatório" quer dizer que o app não oferece como desligar aquela coleta.

**Não marcar:** localização, informações de saúde, dados financeiros, fotos,
vídeos, áudio, arquivos, agenda, contatos e navegação na web. O calendário de
treinos é do próprio app e não lê a agenda do aparelho. O endereço IP que o
login registra serve para segurança, e o app não o usa para descobrir onde a
pessoa está.

## Apps de saúde

- Marcar **Atividade e fitness** (*Activity and Fitness*).
- Não marcar nenhum recurso médico.
- O aviso de saúde já está no fim da descrição completa.

## Outros formulários

| Formulário | Resposta |
|---|---|
| Anúncios | O app **não** contém anúncios |
| Acesso ao app | **Há partes restritas**: precisa de login. Informe um usuário e uma senha de teste (veja abaixo) |
| Público-alvo | 13 a 15, 16 a 17 e 18 anos ou mais. **Não** marcar faixas abaixo de 13 |
| ID de publicidade | O app **não** usa |
| App governamental | Não |
| Recursos financeiros | Nenhum |
| Classificação de conteúdo | Categoria de utilidade ou outros. Responda **não** a violência, sexo, linguagem, drogas, apostas, interação entre usuários, compartilhamento de localização e compras |

### Conta para os avaliadores do Google

Crie no app de produção uma conta só para isso, com o e-mail confirmado e o
tutorial concluído. Informe os dados **direto no console**: nunca escreva a
senha neste repositório, que é público.

## Conferir antes de enviar

- [ ] A versão enviada usa o Firebase de produção, com o banco em São Paulo,
      como diz a política
- [ ] A conta de teste funciona nessa versão
- [ ] Recursos e permissões continuam os mesmos descritos aqui

## Fontes

- [Segurança dos dados](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Declaração de apps de saúde](https://support.google.com/googleplay/android-developer/answer/14738291)
- [Imagens da loja](https://support.google.com/googleplay/android-developer/answer/9866151)
- [O que o Firebase coleta](https://firebase.google.com/docs/android/play-data-disclosure)
