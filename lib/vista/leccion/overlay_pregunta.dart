import 'package:flutter/material.dart';
import '../../core/tema_app.dart';

class SuperposicionPregunta extends StatelessWidget {
  final VoidCallback alCorrecto;
  final VoidCallback alIncorrecto;

  const SuperposicionPregunta(
      {super.key, required this.alCorrecto, required this.alIncorrecto});

  @override
  Widget build(BuildContext context) {
    // Datos de pregunta simulados
    const String pregunta = "2 + 2 = ?";
    final List<String> opciones = ["3", "4", "5"];

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
                color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
          ],
          border: Border.all(color: ColoresApp.azulPrimario, width: 4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              pregunta,
              style: TextStyle(
                fontSize: 48,
                fontFamily: TipografiaApp.fuentePrincipal,
                fontWeight: FontWeight.bold,
                color: ColoresApp.textoPrincipalClaro,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: opciones.map((opcion) {
                return GestureDetector(
                  onTap: () {
                    if (opcion == "4") {
                      alCorrecto();
                    } else {
                      alIncorrecto();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                    decoration: BoxDecoration(
                      color: ColoresApp.azulPrimario,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                            color: ColoresApp.azulOscuro,
                            offset: Offset(0,
                                4)) // Assuming azulOscuro as shadow approximation or use withValues
                      ],
                    ),
                    child: Text(
                      opcion,
                      style: const TextStyle(
                        fontSize: 32,
                        fontFamily: TipografiaApp.fuentePrincipal,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            // Barra de temporizador
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: 0.8,
                color: Colors.orange,
                backgroundColor: Colors.grey[200],
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

