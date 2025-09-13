Diseño (estilo google)

`import 'package:flutter/material.dart';`  
`import 'package:go_router/go_router.dart';`  
  
`class HomeScreen extends StatelessWidget {`  
  `const HomeScreen({super.key});`  
  
  `@override`  
  `Widget build(BuildContext context) {`  
    `return Scaffold(`  
      `appBar: AppBar(title: const Text('Pantalla Principal')),`  
      `body: ListView(`  
        `children: [`  
          `ListTile(`  
            `title: const Text('Opción 1'),`  
            `onTap: () => context.go('/option1'),`  
          `),`  
          `ListTile(`  
            `title: const Text('Opción 2'),`  
            `onTap: () => context.go('/option2'),`  
          `),`  
          `ListTile(`  
            `title: const Text('Opción 3'),`  
            `onTap: () => context.go('/option3'),`  
          `),`  
          `// Puedes agregar más opciones aquí`  
        `],`  
      `),`  
    `);`  
  `}`  
`}`