// ===================================================================
// Manual de usuario dentro de la app (alumno, instructor, administrador).
// Muestra el contenido en es/en/fr y permite descargar el manual
// completo (APA 7) en PDF desde assets/manuales/.
// ===================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../nucleo/componentes/boton_activa.dart';
import '../../nucleo/componentes/estructura_subpantalla.dart';
import '../../nucleo/componentes/tarjeta_app.dart';
import '../../nucleo/servicios/documentos.dart';
import '../../nucleo/tema/tema_app.dart';
import '../../nucleo/utilidades/traducciones.dart';

typedef _L = List<String>; // [español, inglés, francés]

String _t(_L v) =>
    Idioma.actual == 'en' ? v[1] : (Idioma.actual == 'fr' ? v[2] : v[0]);

class _Seccion {
  const _Seccion(this.titulo, this.pasos);
  final _L titulo;
  final List<_L> pasos;
}

class _Manual {
  const _Manual({
    required this.titulo,
    required this.intro,
    required this.secciones,
    required this.pdf,
    required this.nombrePdf,
    required this.fallback,
  });
  final _L titulo;
  final _L intro;
  final List<_Seccion> secciones;
  final String pdf;
  final String nombrePdf;
  final String fallback;
}

// ───────────────────────── ALUMNO ─────────────────────────
const _manualAlumno = _Manual(
  titulo: [
    'Manual de usuario del alumno',
    'Student user manual',
    'Manuel d\'utilisation de l\'étudiant',
  ],
  intro: [
    'Con ACTIVA te inscribes a talleres, clubes y deportes de tu universidad, sumas sesiones y recibes avisos.',
    'With ACTIVA you enroll in your university\'s workshops, clubs and sports, earn sessions and receive notices.',
    'Avec ACTIVA, tu t\'inscris aux ateliers, clubs et sports de ton université, tu cumules des séances et tu reçois des avis.',
  ],
  pdf: 'assets/manuales/manual_alumno.pdf',
  nombrePdf: 'Manual_Usuario_ACTIVA_Alumno',
  fallback: '/perfil/ayuda',
  secciones: [
    _Seccion(['Crear tu cuenta', 'Create your account', 'Créer ton compte'], [
      [
        'En la bienvenida elige Crear cuenta y captura tus datos: nombre, matrícula de 10 dígitos, grupo, correo y especialidad.',
        'On the welcome screen choose Create account and enter your details: name, 10-digit student ID, group, email and specialty.',
        'Sur l\'accueil, choisis Créer un compte et saisis tes données : nom, matricule à 10 chiffres, groupe, courriel et spécialité.',
      ],
      [
        'Crea tu contraseña: mínimo 8 caracteres, una mayúscula y un número.',
        'Create your password: at least 8 characters, one capital letter and one number.',
        'Crée ton mot de passe : au moins 8 caractères, une majuscule et un chiffre.',
      ],
      [
        'Si la olvidas, usa ¿Olvidaste tu contraseña? y escribe el código de 6 dígitos que llega a tu correo.',
        'If you forget it, use Forgot your password? and enter the 6-digit code sent to your email.',
        'Si tu l\'oublies, utilise Mot de passe oublié ? et saisis le code à 6 chiffres reçu par courriel.',
      ],
    ]),
    _Seccion(['Explorar e inscribirte', 'Explore and enroll', 'Explorer et s\'inscrire'], [
      [
        'En Explorar busca por nombre o filtra por categoría.',
        'In Explore, search by name or filter by category.',
        'Dans Explorer, cherche par nom ou filtre par catégorie.',
      ],
      [
        'Abre la actividad, toca Inscribirme y confirma. Recibirás tu comprobante con folio y código QR.',
        'Open the activity, tap Enroll and confirm. You will get your receipt with a folio and QR code.',
        'Ouvre l\'activité, touche S\'inscrire et confirme. Tu recevras ton reçu avec numéro et code QR.',
      ],
      [
        'Si el cupo está lleno o la coordinación cerró las inscripciones, no podrás inscribirte.',
        'If the activity is full or enrollment is closed, you cannot enroll.',
        'Si l\'activité est complète ou si les inscriptions sont fermées, tu ne peux pas t\'inscrire.',
      ],
    ]),
    _Seccion(['Darte de baja', 'Withdraw', 'Se désinscrire'], [
      [
        'En Mis actividades desliza la tarjeta hacia la izquierda, o abre el taller y elige Darme de baja.',
        'In My activities swipe the card to the left, or open the workshop and choose Withdraw.',
        'Dans Mes activités, fais glisser la carte vers la gauche, ou ouvre l\'atelier et choisis Me désinscrire.',
      ],
    ]),
    _Seccion(['Tus sesiones', 'Your sessions', 'Tes séances'], [
      [
        'Cada día que tu instructor te marca asistencia en un taller suma 1 sesión.',
        'Each day your instructor marks you present in a workshop adds 1 session.',
        'Chaque jour où ton instructeur te marque présent dans un atelier ajoute 1 séance.',
      ],
      [
        'Las sesiones se acumulan y no tienen límite. Consúltalas en Perfil > Mi progreso.',
        'Sessions accumulate and have no limit. See them in Profile > My progress.',
        'Les séances s\'accumulent sans limite. Consulte-les dans Profil > Ma progression.',
      ],
      [
        'Descarga tu constancia en Perfil > Mis comprobantes.',
        'Download your certificate in Profile > My receipts.',
        'Télécharge ton attestation dans Profil > Mes reçus.',
      ],
    ]),
    _Seccion(['Avisos, chats y encuestas', 'Notices, chats and surveys', 'Avis, discussions et sondages'], [
      [
        'En Avisos desliza → para archivar o ← para marcar como leído.',
        'In Notices swipe → to archive or ← to mark as read.',
        'Dans Avis, glisse → pour archiver ou ← pour marquer comme lu.',
      ],
      [
        'Al inscribirte a un club puedes chatear con tu grupo y contestar su encuesta.',
        'Once enrolled in a club you can chat with your group and answer its survey.',
        'Une fois inscrit à un club, tu peux discuter avec ton groupe et répondre à son sondage.',
      ],
    ]),
    _Seccion(['Idioma y configuración', 'Language and settings', 'Langue et paramètres'], [
      [
        'En Perfil > Configuración activa notificaciones y sonidos, cambia tu contraseña y elige el idioma (español, inglés o francés).',
        'In Profile > Settings turn notifications and sounds on or off, change your password and choose the language (Spanish, English or French).',
        'Dans Profil > Paramètres, active les notifications et les sons, change ton mot de passe et choisis la langue (espagnol, anglais ou français).',
      ],
    ]),
  ],
);

// ───────────────────────── INSTRUCTOR ─────────────────────────
const _manualInstructor = _Manual(
  titulo: [
    'Manual de usuario del instructor',
    'Instructor user manual',
    'Manuel d\'utilisation de l\'instructeur',
  ],
  intro: [
    'Como instructor pasas lista, publicas avisos y te comunicas con tus grupos.',
    'As an instructor you take attendance, post notices and communicate with your groups.',
    'En tant qu\'instructeur, tu fais l\'appel, publies des avis et communiques avec tes groupes.',
  ],
  pdf: 'assets/manuales/manual_instructor.pdf',
  nombrePdf: 'Manual_Usuario_ACTIVA_Instructor',
  fallback: '/instructor/perfil',
  secciones: [
    _Seccion(['Primer acceso', 'First login', 'Première connexion'], [
      [
        'El administrador te da tu usuario y una contraseña temporal.',
        'The administrator gives you your username and a temporary password.',
        'L\'administrateur te donne ton identifiant et un mot de passe temporaire.',
      ],
      [
        'Al entrar por primera vez crea tu propia contraseña (8 caracteres, una mayúscula y un número).',
        'On your first login create your own password (8 characters, one capital letter and one number).',
        'À la première connexion, crée ton propre mot de passe (8 caractères, une majuscule et un chiffre).',
      ],
    ]),
    _Seccion(['Pasar lista', 'Take attendance', 'Faire l\'appel'], [
      [
        'En Inicio toca Pasar lista, o entra a Asistencia y elige el grupo y la fecha.',
        'In Home tap Take attendance, or go to Attendance and choose the group and date.',
        'Dans Accueil, touche Faire l\'appel, ou va dans Présence et choisis le groupe et la date.',
      ],
      [
        'Marca a cada alumno como presente o falta. Con Marcar todos presentes ahorras tiempo.',
        'Mark each student present or absent. Mark all present saves time.',
        'Marque chaque étudiant présent ou absent. Tout marquer présent fait gagner du temps.',
      ],
      [
        'Guarda la asistencia: se suma 1 sesión a cada alumno presente ese día. Guardar otra vez el mismo día no duplica la sesión.',
        'Save the attendance: 1 session is added to each student present that day. Saving again the same day does not duplicate it.',
        'Enregistre la présence : 1 séance est ajoutée à chaque étudiant présent ce jour-là. Enregistrer à nouveau le même jour ne la duplique pas.',
      ],
    ]),
    _Seccion(['Historial', 'History', 'Historique'], [
      [
        'En Perfil > Historial de asistencia ves las listas guardadas y puedes editarlas.',
        'In Profile > Attendance history you see the saved lists and can edit them.',
        'Dans Profil > Historique de présence, tu vois les listes enregistrées et peux les modifier.',
      ],
    ]),
    _Seccion(['Avisos', 'Notices', 'Avis'], [
      [
        'En Avisos toca Nuevo aviso, elige el grupo y el tipo (informativo, cambio de horario, cancelación o recordatorio).',
        'In Notices tap New notice, choose the group and type (informative, schedule change, cancellation or reminder).',
        'Dans Avis, touche Nouvel avis, choisis le groupe et le type (informatif, changement d\'horaire, annulation ou rappel).',
      ],
      [
        'Escribe título y mensaje y publica. Los alumnos lo ven de inmediato.',
        'Write the title and message and publish. Students see it right away.',
        'Écris le titre et le message puis publie. Les étudiants le voient immédiatement.',
      ],
    ]),
    _Seccion(['Solicitudes al administrador', 'Requests to the administrator', 'Demandes à l\'administrateur'], [
      [
        'En Perfil > Solicitudes al administrador elige el club, el motivo y explica qué pasó (mínimo 10 letras).',
        'In Profile > Requests to the administrator choose the club, the reason and explain what happened (at least 10 letters).',
        'Dans Profil > Demandes à l\'administrateur, choisis le club, le motif et explique ce qui se passe (au moins 10 lettres).',
      ],
      [
        'Revisa el estado: pendiente, atendida o rechazada. Puedes cancelar las pendientes.',
        'Check the status: pending, handled or rejected. You can cancel pending ones.',
        'Vérifie le statut : en attente, traitée ou refusée. Tu peux annuler celles en attente.',
      ],
    ]),
    _Seccion(['Chats grupales', 'Group chats', 'Discussions de groupe'], [
      [
        'Cada taller tiene su chat. Puedes anclar hasta 3, cambiar el fondo y usar emojis y stickers.',
        'Each workshop has its chat. You can pin up to 3, change the background and use emojis and stickers.',
        'Chaque atelier a sa discussion. Tu peux en épingler 3, changer le fond et utiliser des émojis et des stickers.',
      ],
    ]),
  ],
);

// ───────────────────────── ADMINISTRADOR ─────────────────────────
const _manualAdmin = _Manual(
  titulo: [
    'Manual de usuario del administrador',
    'Administrator user manual',
    'Manuel d\'utilisation de l\'administrateur',
  ],
  intro: [
    'El administrador gestiona actividades, instructores, alumnos, avisos, catálogos, periodo escolar y reportes.',
    'The administrator manages activities, instructors, students, notices, catalogs, school period and reports.',
    'L\'administrateur gère les activités, instructeurs, étudiants, avis, catalogues, période scolaire et rapports.',
  ],
  pdf: 'assets/manuales/manual_administrador.pdf',
  nombrePdf: 'Manual_Usuario_ACTIVA_Administrador',
  fallback: '/admin/perfil',
  secciones: [
    _Seccion(['Panel', 'Dashboard', 'Tableau de bord'], [
      [
        'Muestra estudiantes, actividades, inscripciones y cupos, con accesos a Nueva actividad, Instructores y Reportes.',
        'Shows students, activities, enrollments and spots, with shortcuts to New activity, Instructors and Reports.',
        'Affiche étudiants, activités, inscriptions et places, avec des raccourcis vers Nouvelle activité, Instructeurs et Rapports.',
      ],
    ]),
    _Seccion(['Actividades', 'Activities', 'Activités'], [
      [
        'Crea una actividad con foto, nombre, categoría, instructor, lugar, cupo, días, horario y aprendizajes.',
        'Create an activity with photo, name, category, instructor, place, capacity, days, schedule and learning outcomes.',
        'Crée une activité avec photo, nom, catégorie, instructeur, lieu, capacité, jours, horaire et acquis.',
      ],
      [
        'La app revisa que el instructor y el lugar no tengan horarios traslapados.',
        'The app checks that the instructor and the place have no overlapping schedules.',
        'L\'application vérifie que l\'instructeur et le lieu n\'ont pas d\'horaires qui se chevauchent.',
      ],
      [
        'Puedes desactivar (reversible) o eliminar. Con alumnos inscritos solo se permite desactivar.',
        'You can deactivate (reversible) or delete. With enrolled students only deactivation is allowed.',
        'Tu peux désactiver (réversible) ou supprimer. Avec des étudiants inscrits, seule la désactivation est permise.',
      ],
    ]),
    _Seccion(['Instructores y alumnos', 'Instructors and students', 'Instructeurs et étudiants'], [
      [
        'Al agregar un instructor se genera una contraseña temporal que se muestra una sola vez: entrégala de inmediato.',
        'When you add an instructor a temporary password is generated and shown only once: hand it over right away.',
        'Lorsque tu ajoutes un instructeur, un mot de passe temporaire est généré et affiché une seule fois : remets-le tout de suite.',
      ],
      [
        'Los alumnos acumulan sesiones (1 por día de asistencia, sin límite). Puedes editarlos, desactivarlos o eliminarlos.',
        'Students accumulate sessions (1 per attendance day, no limit). You can edit, deactivate or delete them.',
        'Les étudiants cumulent des séances (1 par jour de présence, sans limite). Tu peux les modifier, désactiver ou supprimer.',
      ],
    ]),
    _Seccion(['Solicitudes y avisos', 'Requests and notices', 'Demandes et avis'], [
      [
        'En Solicitudes de instructores atiende o rechaza; si piden más lugares, indica cuántos agregar al cupo.',
        'In Instructor requests accept or reject; if they ask for more spots, say how many to add.',
        'Dans Demandes des instructeurs, accepte ou refuse ; s\'ils demandent plus de places, indique combien ajouter.',
      ],
      [
        'Los Avisos generales llegan a todos los usuarios.',
        'General notices reach all users.',
        'Les avis généraux arrivent à tous les utilisateurs.',
      ],
    ]),
    _Seccion(['Catálogos y administradores', 'Catalogs and administrators', 'Catalogues et administrateurs'], [
      [
        'Categorías y Especialidades alimentan los filtros y el registro de alumnos.',
        'Categories and Specialties feed the filters and the student sign-up.',
        'Les catégories et spécialités alimentent les filtres et l\'inscription des étudiants.',
      ],
      [
        'En Administradores no puedes desactivar ni eliminar tu propia cuenta, y siempre debe quedar uno activo.',
        'In Administrators you cannot deactivate or delete your own account, and at least one must remain active.',
        'Dans Administrateurs, tu ne peux ni désactiver ni supprimer ton propre compte, et il doit en rester un actif.',
      ],
    ]),
    _Seccion(['Periodo escolar', 'School period', 'Période scolaire'], [
      [
        'Con Inscripciones abiertas y Permitir bajas controlas si los alumnos pueden inscribirse o darse de baja. Presiona Guardar periodo.',
        'With Enrollment open and Allow withdrawals you control whether students can enroll or withdraw. Press Save period.',
        'Avec Inscriptions ouvertes et Autoriser les désinscriptions, tu contrôles si les étudiants peuvent s\'inscrire ou se désinscrire. Appuie sur Enregistrer la période.',
      ],
    ]),
    _Seccion(['Reportes', 'Reports', 'Rapports'], [
      [
        'Consulta el resumen del ciclo y descarga reportes en PDF, Word o Excel.',
        'See the cycle summary and download reports in PDF, Word or Excel.',
        'Consulte le résumé du cycle et télécharge les rapports en PDF, Word ou Excel.',
      ],
    ]),
  ],
);

enum RolManual { alumno, instructor, admin }

class PantallaManualUsuario extends StatelessWidget {
  const PantallaManualUsuario({super.key, required this.rol});
  final RolManual rol;

  _Manual get _m => switch (rol) {
    RolManual.alumno => _manualAlumno,
    RolManual.instructor => _manualInstructor,
    RolManual.admin => _manualAdmin,
  };

  Future<void> _descargar(BuildContext context) => descargarPdfConfirmando(
    context,
    nombreDoc: _m.nombrePdf,
    titulo: '¿Descargar manual?'.tr,
    generar: () async {
      final datos = await rootBundle.load(_m.pdf);
      await Documentos.guardarPdfBytes(
        datos.buffer.asUint8List(),
        _m.nombrePdf,
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final m = _m;
    return EstructuraSubpantalla(
      title: 'Manual de usuario'.tr,
      fallback: m.fallback,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            _t(m.titulo),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: ColoresApp.navy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _t(m.intro),
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: ColoresApp.muted,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < m.secciones.length; i++) ...[
            TarjetaApp(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${i + 1}. ${_t(m.secciones[i].titulo)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: ColoresApp.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final p in m.secciones[i].pasos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 6, right: 8),
                            child: Icon(
                              Icons.circle,
                              size: 6,
                              color: ColoresApp.primary,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              _t(p),
                              style: const TextStyle(fontSize: 13, height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          BotonActiva(
            etiqueta: 'Descargar manual en PDF'.tr,
            icono: Icons.picture_as_pdf_rounded,
            alPresionar: () => _descargar(context),
          ),
          const SizedBox(height: 8),
          Text(
            'El manual completo en PDF está redactado en español (formato APA 7).'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: ColoresApp.muted),
          ),
        ],
      ),
    );
  }
}
