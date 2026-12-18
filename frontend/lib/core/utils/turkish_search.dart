/// Search keys only. Keep the original value for display and persistence.
String turkishSearchKey(String text) => text
    .trim()
    .replaceAll('İ', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i')
    .replaceAll('ç', 'c')
    .replaceAll('ğ', 'g')
    .replaceAll('ö', 'o')
    .replaceAll('ş', 's')
    .replaceAll('ü', 'u')
    .replaceAllMapped(_decomposed, (match) => match[0]![0]);

final _decomposed = RegExp('[cs]\u0327|g\u0306|[ou]\u0308|i\u0307');
