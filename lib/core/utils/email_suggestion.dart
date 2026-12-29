/// Erros comuns de digitação, por domínio correto. Só entram endereços que
/// não são provedores reais: `yahoo.com.br` ou `ymail.com`, por exemplo, são
/// válidos e não podem ser "corrigidos".
const _typosByDomain = {
  'gmail.com': [
    'gmail.com.br', // não recebe e-mail
    'gmail.con',
    'gmail.co',
    'gmail.cm',
    'gmail.om',
    'gmail.comm',
    'gmail.br',
    'gmial.com',
    'gmai.com',
    'gmal.com',
    'gmil.com',
    'gamil.com',
    'gmaill.com',
    'gnail.com',
  ],
  'hotmail.com': [
    'hotmail.con',
    'hotmail.co',
    'hotmail.comm',
    'hotmial.com',
    'hotmal.com',
    'hotmai.com',
    'hotmil.com',
    'homail.com',
  ],
  'outlook.com': [
    'outlook.con',
    'outlook.co',
    'outlok.com',
    'outloo.com',
    'outloook.com',
  ],
  'yahoo.com': ['yahoo.con', 'yahoo.comm', 'yaho.com', 'yahho.com'],
  'yahoo.com.br': ['yaho.com.br', 'yahho.com.br'],
  'icloud.com': ['icloud.con', 'icloud.co', 'iclod.com', 'iclould.com'],
};

/// Endereço corrigido, se o domínio parecer digitado errado; senão, null.
String? suggestEmailFix(String email) {
  final trimmed = email.trim();
  final at = trimmed.lastIndexOf('@');
  if (at <= 0) return null;
  final domain = trimmed.substring(at + 1).toLowerCase();
  for (final entry in _typosByDomain.entries) {
    if (entry.value.contains(domain)) {
      return '${trimmed.substring(0, at)}@${entry.key}';
    }
  }
  return null;
}
