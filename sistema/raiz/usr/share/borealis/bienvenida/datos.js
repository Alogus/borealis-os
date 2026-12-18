// Borealis OS · Bienvenida: los datos de los pasos (ficha os-bienvenida v2.1).
// Todo vive dentro del sistema: la búsqueda de ciudades funciona sin internet (§ 3 › 2).
.pragma library

// Ciudad, país, zona horaria, idioma y teclado que propone
var ciudades = [
    ["Bogotá", "Colombia", "America/Bogota", "es", "Español (Latinoamérica)"],
    ["Medellín", "Colombia", "America/Bogota", "es", "Español (Latinoamérica)"],
    ["Cali", "Colombia", "America/Bogota", "es", "Español (Latinoamérica)"],
    ["Barranquilla", "Colombia", "America/Bogota", "es", "Español (Latinoamérica)"],
    ["Cartagena", "Colombia", "America/Bogota", "es", "Español (Latinoamérica)"],
    ["Bucaramanga", "Colombia", "America/Bogota", "es", "Español (Latinoamérica)"],
    ["Pereira", "Colombia", "America/Bogota", "es", "Español (Latinoamérica)"],
    ["Ciudad de México", "México", "America/Mexico_City", "es", "Español (Latinoamérica)"],
    ["Guadalajara", "México", "America/Mexico_City", "es", "Español (Latinoamérica)"],
    ["Monterrey", "México", "America/Monterrey", "es", "Español (Latinoamérica)"],
    ["Ciudad de Guatemala", "Guatemala", "America/Guatemala", "es", "Español (Latinoamérica)"],
    ["San José", "Costa Rica", "America/Costa_Rica", "es", "Español (Latinoamérica)"],
    ["Panamá", "Panamá", "America/Panama", "es", "Español (Latinoamérica)"],
    ["La Habana", "Cuba", "America/Havana", "es", "Español (Latinoamérica)"],
    ["Santo Domingo", "República Dominicana", "America/Santo_Domingo", "es", "Español (Latinoamérica)"],
    ["San Juan", "Puerto Rico", "America/Puerto_Rico", "es", "Español (Latinoamérica)"],
    ["Caracas", "Venezuela", "America/Caracas", "es", "Español (Latinoamérica)"],
    ["Quito", "Ecuador", "America/Guayaquil", "es", "Español (Latinoamérica)"],
    ["Guayaquil", "Ecuador", "America/Guayaquil", "es", "Español (Latinoamérica)"],
    ["Lima", "Perú", "America/Lima", "es", "Español (Latinoamérica)"],
    ["La Paz", "Bolivia", "America/La_Paz", "es", "Español (Latinoamérica)"],
    ["Santiago", "Chile", "America/Santiago", "es", "Español (Latinoamérica)"],
    ["Buenos Aires", "Argentina", "America/Argentina/Buenos_Aires", "es", "Español (Latinoamérica)"],
    ["Córdoba", "Argentina", "America/Argentina/Cordoba", "es", "Español (Latinoamérica)"],
    ["Montevideo", "Uruguay", "America/Montevideo", "es", "Español (Latinoamérica)"],
    ["Asunción", "Paraguay", "America/Asuncion", "es", "Español (Latinoamérica)"],
    ["Madrid", "España", "Europe/Madrid", "es", "Español (España)"],
    ["Barcelona", "España", "Europe/Madrid", "es", "Español (España)"],
    ["Sevilla", "España", "Europe/Madrid", "es", "Español (España)"],
    ["São Paulo", "Brasil", "America/Sao_Paulo", "pt", "Português (Brasil)"],
    ["Rio de Janeiro", "Brasil", "America/Sao_Paulo", "pt", "Português (Brasil)"],
    ["Lisboa", "Portugal", "Europe/Lisbon", "pt", "Português (Portugal)"],
    ["New York", "Estados Unidos", "America/New_York", "en", "English (US)"],
    ["Miami", "Estados Unidos", "America/New_York", "en", "English (US)"],
    ["Los Angeles", "Estados Unidos", "America/Los_Angeles", "en", "English (US)"],
    ["Chicago", "Estados Unidos", "America/Chicago", "en", "English (US)"],
    ["Toronto", "Canadá", "America/Toronto", "en", "English (US)"],
    ["London", "Reino Unido", "Europe/London", "en", "English (UK)"],
    ["Dublin", "Irlanda", "Europe/Dublin", "en", "English (UK)"],
    ["Paris", "Francia", "Europe/Paris", "fr", "Français (AZERTY)"],
    ["Berlin", "Alemania", "Europe/Berlin", "de", "Deutsch (QWERTZ)"],
    ["Roma", "Italia", "Europe/Rome", "it", "Italiano"],
    ["Amsterdam", "Países Bajos", "Europe/Amsterdam", "nl", "Nederlands"],
    ["Warszawa", "Polonia", "Europe/Warsaw", "pl", "Polski"],
    ["İstanbul", "Turquía", "Europe/Istanbul", "tr", "Türkçe"],
    ["Москва", "Rusia", "Europe/Moscow", "ru", "Русский"],
    ["Cairo", "Egipto", "Africa/Cairo", "ar", "العربية"],
    ["Delhi", "India", "Asia/Kolkata", "hi", "हिन्दी"],
    ["北京", "China", "Asia/Shanghai", "zh", "中文"],
    ["Tokyo", "Japón", "Asia/Tokyo", "ja", "日本語"],
    ["Seoul", "Corea del Sur", "Asia/Seoul", "ko", "한국어"],
    ["Sydney", "Australia", "Australia/Sydney", "en", "English (US)"]
];

var idiomas = [
    ["es", "Español"], ["en", "English"], ["pt", "Português"], ["fr", "Français"], ["de", "Deutsch"],
    ["it", "Italiano"], ["ca", "Català"], ["nl", "Nederlands"], ["pl", "Polski"], ["tr", "Türkçe"],
    ["ru", "Русский"], ["ar", "العربية"], ["hi", "हिन्दी"], ["zh", "中文"], ["ja", "日本語"], ["ko", "한국어"]
];

var teclados = [
    "Español (Latinoamérica)", "Español (España)", "English (US)", "English (US, internacional)", "English (UK)",
    "Português (Brasil)", "Português (Portugal)", "Français (AZERTY)", "Français (Canadá)", "Deutsch (QWERTZ)",
    "Italiano", "Nederlands", "Polski", "Türkçe", "Русский", "العربية", "हिन्दी", "中文", "日本語", "한국어"
];

// Textos del paso 2 (cambiar el idioma cambia la Bienvenida al instante). En este ensayo, como en el
// prototipo, solo español, portugués e inglés; el resto llega con las traducciones del sistema.
var textos = {
    es: { t: "¿Dónde estás?", s: "Con tu ciudad ponemos el idioma, el teclado y la hora. Puedes cambiarlos aquí mismo.",
          c: "Ciudad", l: "Idioma", k: "Teclado", n: "Borealis solo guarda el nombre de tu ciudad, no tu ubicación.",
          nada: "No encontramos esa ciudad.", buscar: "Busca", siguiente: "Siguiente", atras: "Atrás" },
    pt: { t: "Onde você está?", s: "Com a sua cidade definimos o idioma, o teclado e a hora. Você pode mudá-los aqui mesmo.",
          c: "Cidade", l: "Idioma", k: "Teclado", n: "O Borealis só guarda o nome da sua cidade, não a sua localização.",
          nada: "Não encontramos essa cidade.", buscar: "Buscar", siguiente: "Avançar", atras: "Voltar" },
    en: { t: "Where are you?", s: "With your city we set the language, the keyboard and the time. You can change them right here.",
          c: "City", l: "Language", k: "Keyboard", n: "Borealis only keeps the name of your city, not your location.",
          nada: "We couldn't find that city.", buscar: "Search", siguiente: "Next", atras: "Back" }
};

// 19 avatares del launcher + 8 de color con el isotipo blanco (§ 3 › 3)
var avatares = ["astronauta-1", "astronauta-2", "astronauta-3", "cohete", "satelite", "ovni", "luna", "venus",
                "tierra", "marte", "jupiter", "saturno", "urano", "alien-h", "alien-m", "galaxia",
                "estrella-blanca", "estrella-lily", "estrella-peach"];
var coloresAvatar = ["#5b4a8a", "#8a4a5b", "#a5603f", "#3d6f9e", "#3f7a5c", "#7a6a3f", "#3c3448", "#171519"];

// Paso 7 (§ 3 › 7): el predeterminado primero, luego Borealis · Aurora y Cortinas (cuando llegue su
// paquete) y las 4 bases en la mezcla Borealis. Mientras Andrés elige el definitivo, el predeterminado
// es Borealis (Cortinas todavía no tiene paquete).
var predeterminado = "Borealis";
var fondos = [
    { carpeta: "Borealis", nombre: "Borealis" },
    { carpeta: "Borealis-Aurora", nombre: "Borealis · Aurora" },
    { carpeta: "Aurora-Borealis", nombre: "Aurora" },
    { carpeta: "Luces-Borealis", nombre: "Luces" },
    { carpeta: "Estela-Borealis", nombre: "Estela" },
    { carpeta: "Horizonte-Borealis", nombre: "Horizonte" }
];

// Los colores de la marca (la Bienvenida siempre se ve en Borealis)
var lily = "#B79CFE";
var peach = "#E99794";
var melon = "#FE9565";
var night = "#171519";

// Primer arranque (3c): cómo se le dice al sistema cada teclado ([distribución, variante]),
// el código de cada país y el país por defecto de cada idioma (para el idioma del sistema, p. ej. es_CO)
var xkb = {
    "Español (Latinoamérica)": ["latam", ""], "Español (España)": ["es", ""], "English (US)": ["us", ""],
    "English (US, internacional)": ["us", "intl"], "English (UK)": ["gb", ""], "Português (Brasil)": ["br", ""],
    "Português (Portugal)": ["pt", ""], "Français (AZERTY)": ["fr", ""], "Français (Canadá)": ["ca", ""],
    "Deutsch (QWERTZ)": ["de", ""], "Italiano": ["it", ""], "Nederlands": ["us", ""], "Polski": ["pl", ""],
    "Türkçe": ["tr", ""], "Русский": ["us,ru", ","], "العربية": ["us,ara", ","], "हिन्दी": ["us,in", ","],
    "中文": ["cn", ""], "日本語": ["jp", ""], "한국어": ["kr", ""]
};
var paises = {
    "Alemania": "DE", "Argentina": "AR", "Australia": "AU", "Bolivia": "BO", "Brasil": "BR", "Canadá": "CA",
    "Chile": "CL", "China": "CN", "Colombia": "CO", "Corea del Sur": "KR", "Costa Rica": "CR", "Cuba": "CU",
    "Ecuador": "EC", "Egipto": "EG", "España": "ES", "Estados Unidos": "US", "Francia": "FR", "Guatemala": "GT",
    "India": "IN", "Irlanda": "IE", "Italia": "IT", "Japón": "JP", "México": "MX", "Panamá": "PA",
    "Paraguay": "PY", "Países Bajos": "NL", "Perú": "PE", "Polonia": "PL", "Portugal": "PT", "Puerto Rico": "PR",
    "Reino Unido": "GB", "República Dominicana": "DO", "Rusia": "RU", "Turquía": "TR", "Uruguay": "UY", "Venezuela": "VE"
};
var paisDelIdioma = { es: "ES", en: "US", pt: "BR", fr: "FR", de: "DE", it: "IT", ca: "ES", nl: "NL", pl: "PL",
                      tr: "TR", ru: "RU", ar: "EG", hi: "IN", zh: "CN", ja: "JP", ko: "KR" };
// El idioma del sistema: el del idioma elegido con el país de la ciudad si ahí se habla; si no, el de siempre
function locale(idioma, ciudad) {
    var pais = ciudad[3] === idioma ? paises[ciudad[1]] : paisDelIdioma[idioma];
    return idioma + "_" + (pais || paisDelIdioma[idioma] || "US") + ".UTF-8";
}
