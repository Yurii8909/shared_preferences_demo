import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SharedPreferences Demo',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const SharedPreferencesDemo(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SharedPreferencesDemo extends StatefulWidget {
  const SharedPreferencesDemo({super.key});

  @override
  State<SharedPreferencesDemo> createState() => _SharedPreferencesDemoState();
}

class _SharedPreferencesDemoState extends State<SharedPreferencesDemo> {
  // Ключі для збереження
  static const String keyInt = 'my_int';
  static const String keyString = 'my_string';
  static const String keyBool = 'my_bool';
  static const String keyTheme = 'dark_theme';
  static const String keyUserText = 'user_text';

  // Змінні
  int savedInt = 0;
  String savedString = '';
  bool savedBool = false;
  bool isDarkTheme = false;
  String savedUserText = '';

  final TextEditingController textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  // Завантаження всіх даних
  Future<void> loadAllData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      savedInt = prefs.getInt(keyInt) ?? 0;
      savedString = prefs.getString(keyString) ?? '';
      savedBool = prefs.getBool(keyBool) ?? false;
      isDarkTheme = prefs.getBool(keyTheme) ?? false;
      savedUserText = prefs.getString(keyUserText) ?? '';
    });
  }

  // Збереження Int
  Future<void> saveInt(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyInt, value);
    setState(() => savedInt = value);
    showMessage('Int збережено: $value');
  }

  // Збереження String
  Future<void> saveString(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyString, value);
    setState(() => savedString = value);
    showMessage('String збережено: $value');
  }

  // Збереження Bool
  Future<void> saveBool(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyBool, value);
    setState(() => savedBool = value);
    showMessage('Bool збережено: $value');
  }

  // Збереження тексту з TextField
  Future<void> saveUserText() async {
    if (textController.text.isEmpty) {
      showMessage('Введіть текст!');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyUserText, textController.text);
    setState(() => savedUserText = textController.text);
    showMessage('Текст збережено: ${textController.text}');
    textController.clear();
  }

  // Оновлення Int (+1)
  Future<void> updateInt() async {
    await saveInt(savedInt + 1);
  }

  // Видалення даних за ключем
  Future<void> removeData(String key, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
    setState(() {
      if (key == keyInt) savedInt = 0;
      if (key == keyString) savedString = '';
      if (key == keyBool) savedBool = false;
      if (key == keyUserText) savedUserText = '';
    });
    showMessage('$name видалено');
  }

  // Очищення всіх даних
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await loadAllData();
    showMessage('Всі дані видалено');
  }

  // Перемикання теми
  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    bool newValue = !isDarkTheme;
    await prefs.setBool(keyTheme, newValue);
    setState(() => isDarkTheme = newValue);
    showMessage(newValue ? 'Темна тема увімкнена' : 'Світла тема увімкнена');
  }

  void showMessage(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(seconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: isDarkTheme ? ThemeData.dark() : ThemeData.light(),
      title: 'SharedPreferences Demo',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('SharedPreferences Demo'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('📦 Збереження простих типів даних',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              // Int
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Int (ціле число)',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Значення: $savedInt',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ElevatedButton(
                              onPressed: () => saveInt(42),
                              child: const Text('42')),
                          ElevatedButton(
                              onPressed: () => saveInt(100),
                              child: const Text('100')),
                          ElevatedButton(
                              onPressed: updateInt, child: const Text('+1')),
                          ElevatedButton(
                            onPressed: () => removeData(keyInt, 'Int'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red),
                            child: const Text('Видалити'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // String
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('String (рядок)',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                          'Значення: ${savedString.isEmpty ? "(пусто)" : savedString}',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ElevatedButton(
                              onPressed: () => saveString('Hello'),
                              child: const Text('Hello')),
                          ElevatedButton(
                              onPressed: () => saveString('Flutter'),
                              child: const Text('Flutter')),
                          ElevatedButton(
                            onPressed: () => removeData(keyString, 'String'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red),
                            child: const Text('Видалити'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Bool
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Bool (логічне)',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Значення: $savedBool',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ElevatedButton(
                              onPressed: () => saveBool(true),
                              child: const Text('true')),
                          ElevatedButton(
                              onPressed: () => saveBool(false),
                              child: const Text('false')),
                          ElevatedButton(
                            onPressed: () => removeData(keyBool, 'Bool'),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red),
                            child: const Text('Видалити'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text('⚙️ Практичне застосування',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Темна тема', style: TextStyle(fontSize: 16)),
                      Switch(
                          value: isDarkTheme, onChanged: (_) => toggleTheme()),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text('✏️ Самостійна робота',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: textController,
                        decoration: const InputDecoration(
                          labelText: 'Введіть текст',
                          border: OutlineInputBorder(),
                          hintText: 'Наприклад: Мої нотатки...',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: saveUserText,
                              icon: const Icon(Icons.save),
                              label: const Text('Зберегти'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => removeData(keyUserText, 'Текст'),
                              icon: const Icon(Icons.delete),
                              label: const Text('Видалити'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDarkTheme
                              ? const Color.fromARGB(255, 82, 82, 82)
                              : const Color.fromARGB(255, 255, 255, 255),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.text_fields),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Збережений текст: ${savedUserText.isEmpty ? "(пусто)" : savedUserText}',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Center(
                child: ElevatedButton.icon(
                  onPressed: clearAllData,
                  icon: const Icon(Icons.delete_sweep),
                  label: const Text('Очистити ВСІ дані'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
