/// Cümledeki bir kelimeye göre küçük bir resim (emoji) seçer. Ders örneklerinde
/// ve soru kartlarında konuyu gözde canlandırmak için kullanılır.
const _words = <String, String>{
  // hayvanlar
  'cat': '🐱', 'dog': '🐶', 'bird': '🐦', 'fish': '🐟', 'horse': '🐴',
  'mouse': '🐭', 'mice': '🐭', 'sheep': '🐑', 'elephant': '🐘', 'fox': '🦊',
  'cow': '🐄', 'chicken': '🐔', 'penguin': '🐧', 'lion': '🦁', 'camel': '🐪',
  'duck': '🦆', 'rabbit': '🐰', 'monkey': '🐵', 'bee': '🐝',
  // yiyecek ve içecek
  'apple': '🍎', 'orange': '🍊', 'banana': '🍌', 'egg': '🥚', 'milk': '🥛',
  'tea': '🍵', 'coffee': '☕', 'water': '💧', 'bread': '🍞', 'cake': '🍰',
  'rice': '🍚', 'pizza': '🍕', 'cheese': '🧀', 'chocolate': '🍫', 'soup': '🍲',
  'juice': '🧃', 'sandwich': '🥪', 'breakfast': '🍳', 'lunch': '🥗',
  'dinner': '🍽️', 'sugar': '🧂', 'salt': '🧂', 'biscuit': '🍪', 'meat': '🥩',
  'sushi': '🍣', 'fruit': '🍓', 'vegetables': '🥦', 'butter': '🧈',
  // eşyalar
  'book': '📖', 'pen': '🖊️', 'phone': '📱', 'bag': '👜', 'key': '🔑',
  'keys': '🔑', 'umbrella': '☂️', 'coat': '🧥', 'jacket': '🧥', 'shoes': '👟',
  'hat': '🎩', 'shirt': '👕', 'window': '🪟', 'door': '🚪', 'table': '🪑',
  'chair': '🪑', 'bed': '🛏️', 'lamp': '💡', 'sofa': '🛋️', 'fridge': '🧊',
  'glass': '🥛', 'cup': '☕', 'bottle': '🍼', 'box': '📦', 'ticket': '🎫',
  'tickets': '🎫',
  'map': '🗺️',
  'camera': '📷',
  'photo': '🖼️',
  'photos': '🖼️',
  'picture': '🖼️', 'clock': '🕒', 'wallet': '👛', 'letter': '✉️',
  'letters': '✉️', 'email': '📧', 'computer': '💻', 'laptop': '💻',
  'knife': '🔪', 'bike': '🚲', 'bicycle': '🚲', 'piano': '🎹', 'guitar': '🎸',
  'toys': '🧸', 'money': '💰', 'present': '🎁', 'gift': '🎁', 'seat': '💺',
  // ulaşım
  'car': '🚗', 'bus': '🚌', 'train': '🚆', 'plane': '✈️', 'taxi': '🚕',
  'bridge': '🌉',
  'station': '🚉',
  'road': '🛣️',
  'trip': '🧳',
  'holiday': '🏖️',
  // yerler
  'house': '🏠', 'home': '🏠', 'school': '🏫', 'bank': '🏦', 'hospital': '🏥',
  'hotel': '🏨', 'shop': '🛍️', 'market': '🛒', 'park': '🌳', 'garden': '🌷',
  'cinema': '🎬', 'city': '🏙️', 'town': '🏘️', 'river': '🏞️', 'sea': '🌊',
  'beach': '🏖️', 'mountain': '⛰️', 'mountains': '⛰️', 'library': '📚',
  'office': '🏢', 'museum': '🏛️', 'village': '🏘️', 'kitchen': '🍳',
  'pool': '🏊', 'university': '🎓',
  // doğa ve hava
  'tree': '🌳', 'flower': '🌸', 'flowers': '🌸', 'sun': '☀️', 'moon': '🌙',
  'star': '⭐', 'stars': '⭐', 'rain': '🌧️', 'raining': '🌧️', 'rains': '🌧️',
  'snow': '❄️', 'snowing': '❄️', 'snows': '❄️', 'cloud': '☁️', 'clouds': '☁️',
  'wind': '💨', 'storm': '⛈️', 'weather': '🌤️', 'winter': '❄️',
  'summer': '☀️', 'sky': '🌌', 'cold': '🥶', 'ice': '🧊',
  // insanlar ve meslekler
  'doctor': '🧑‍⚕️', 'nurse': '🧑‍⚕️', 'teacher': '🧑‍🏫', 'pilot': '🧑‍✈️',
  'cook': '🧑‍🍳', 'chef': '🧑‍🍳', 'singer': '🎤', 'engineer': '🧑‍🔧',
  'actor': '🎭', 'artist': '🎨', 'farmer': '🧑‍🌾', 'baby': '👶',
  'child': '🧒', 'children': '🧒', 'boy': '👦', 'boys': '👦', 'girl': '👧',
  'man': '👨', 'men': '👨', 'woman': '👩', 'women': '👩', 'family': '👪',
  'mother': '👩', 'mum': '👩', 'father': '👨', 'dad': '👨', 'police': '👮',
  'thief': '🥷', 'students': '🧑‍🎓', 'student': '🧑‍🎓',
  // etkinlikler
  'music': '🎵', 'song': '🎶', 'football': '⚽', 'chess': '♟️', 'tennis': '🎾',
  'game': '🎮', 'games': '🎮', 'film': '🎬', 'movie': '🎬', 'tv': '📺',
  'birthday': '🎂', 'party': '🎉', 'wedding': '💒', 'exam': '📝', 'test': '📝',
  'homework': '📝', 'dance': '💃', 'dancing': '💃', 'swim': '🏊',
  'swimming': '🏊', 'run': '🏃', 'running': '🏃', 'sleep': '😴',
  'sleeping': '😴', 'cooking': '🧑‍🍳', 'reading': '📖', 'writing': '✍️',
  'walk': '🚶', 'walking': '🚶', 'drive': '🚗', 'driving': '🚗',
  'shower': '🚿', 'lottery': '🎰',
  // duygular
  'hungry': '🍽️', 'thirsty': '🥤', 'tired': '😴', 'happy': '😊', 'sad': '😢',
  'angry': '😠', 'afraid': '😨', 'busy': '⏳', 'late': '⏰', 'ill': '🤒',
  'sick': '🤒', 'cough': '🤧', 'laugh': '😂', 'laughing': '😂',
  'crying': '😢', 'cries': '😢', 'cry': '😢', 'smile': '😊', 'smiled': '😊',
  'boring': '🥱', 'bored': '🥱', 'excited': '🤩', 'exciting': '🤩',
  'surprised': '😲', 'nice': '🙂',
};

const _irregular = {
  'wolves': 'wolf',
  'leaves': 'leaf',
  'knives': 'knife',
  'feet': 'foot',
  'teeth': 'tooth',
};

String? _lookup(String w) {
  final hit = _words[w] ?? _words[_irregular[w] ?? ''];
  if (hit != null) return hit;
  if (w.endsWith('ies')) return _words['${w.substring(0, w.length - 3)}y'];
  if (w.endsWith('es') && w.length > 3) {
    final r = _words[w.substring(0, w.length - 2)];
    if (r != null) return r;
  }
  if (w.endsWith('s') && w.length > 2) {
    return _words[w.substring(0, w.length - 1)];
  }
  return null;
}

/// Cümlede geçen ilk tanıdık kelimenin resmi; yoksa null.
String? pictureFor(String text) {
  for (final raw in text.toLowerCase().split(RegExp(r"[^a-z']+"))) {
    final w = raw.replaceAll("'", '');
    if (w.isEmpty || w == 's') continue;
    final p = _lookup(w);
    if (p != null) return p;
  }
  return null;
}
