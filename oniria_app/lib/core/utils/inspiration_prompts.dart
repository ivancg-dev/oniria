import 'dart:math';

/// Banco de sugerencias breves para iniciar una entrada.
class InspirationPrompts {
  static final _random = Random();

  static const _es = [
    'Que recuerdas al despertar?',
    'Que emocion dominaba el sueno?',
    'Habia algun lugar que reconocieras?',
    'Que persona o simbolo se repetia?',
    'Que detalle pequeno parecia importante?',
    'Como termino la escena?',
    'Que color, sonido u olor recuerdas?',
    'Que necesitabas decir en el sueno?',
  ];

  static const _en = [
    'What do you remember when waking up?',
    'Which emotion shaped the dream?',
    'Was there a place you recognized?',
    'Which person or symbol repeated itself?',
    'Which small detail felt important?',
    'How did the scene end?',
    'Which color, sound, or smell do you remember?',
    'What did you need to say in the dream?',
  ];

  static String random(String languageCode) {
    final prompts = languageCode == 'es' ? _es : _en;
    return prompts[_random.nextInt(prompts.length)];
  }
}
