import 'package:flutter/material.dart';

import '../../models/movil/veterinary_content.dart';

class VeterinaryCatalogRepository {
  const VeterinaryCatalogRepository();

  List<VeterinaryService> get services => const <VeterinaryService>[
    VeterinaryService(
      icon: Icons.healing_outlined,
      title: 'Dermatología',
      subtitle: 'Atención veterinaria especializada',
      actionLabel: 'Consultar',
      action: ServiceAction.showNotice,
      message: 'Consulta disponibilidad de dermatología en EIVET.',
    ),
    VeterinaryService(
      icon: Icons.science_outlined,
      title: 'Citología',
      subtitle: 'Estudios citológicos veterinarios',
      actionLabel: 'Consultar',
      action: ServiceAction.showNotice,
      message: 'Consulta disponibilidad de citología en EIVET.',
    ),
    VeterinaryService(
      icon: Icons.health_and_safety_outlined,
      title: 'Tratamientos oncológicos',
      subtitle: 'Atención oncológica veterinaria',
      actionLabel: 'Consultar',
      action: ServiceAction.showNotice,
      message: 'Consulta disponibilidad de tratamientos oncológicos en EIVET.',
    ),
    VeterinaryService(
      icon: Icons.electric_bolt_outlined,
      title: 'Electroquimioterapia',
      subtitle: 'Tratamiento veterinario especializado',
      actionLabel: 'Consultar',
      action: ServiceAction.showNotice,
      message: 'Consulta disponibilidad de electroquimioterapia en EIVET.',
    ),
    VeterinaryService(
      icon: Icons.ac_unit,
      title: 'Criocirugía',
      subtitle: 'Procedimiento quirúrgico especializado',
      actionLabel: 'Consultar',
      action: ServiceAction.showNotice,
      message: 'Consulta disponibilidad de criocirugía en EIVET.',
    ),
    VeterinaryService(
      icon: Icons.monitor_heart_outlined,
      title: 'Ecografías',
      subtitle: 'Diagnóstico por imagen',
      actionLabel: 'Consultar',
      action: ServiceAction.showNotice,
      message: 'Consulta disponibilidad de ecografías en EIVET.',
    ),
    VeterinaryService(
      icon: Icons.content_cut_outlined,
      title: 'Cirugías',
      subtitle: 'Procedimientos quirúrgicos veterinarios',
      actionLabel: 'Consultar',
      action: ServiceAction.showNotice,
      message: 'Consulta disponibilidad de cirugías en EIVET.',
    ),
  ];

  List<VeterinaryService> get featuredServices => const <VeterinaryService>[
    VeterinaryService(
      icon: Icons.healing_outlined,
      title: 'Dermatología',
      subtitle: 'Atención veterinaria especializada',
      actionLabel: 'Ver mis mascotas',
      action: ServiceAction.openPets,
    ),
    VeterinaryService(
      icon: Icons.health_and_safety_outlined,
      title: 'Tratamientos oncológicos',
      subtitle: 'Atención oncológica veterinaria',
      actionLabel: 'Ver mis mascotas',
      action: ServiceAction.openPets,
    ),
  ];

  List<ProjectFeature> get projectFeatures => const <ProjectFeature>[
    ProjectFeature(
      icon: Icons.pets_outlined,
      title: 'Gestión de mascotas',
      detail:
          'Consulta de fichas de mascotas registradas por el personal veterinario.',
    ),
    ProjectFeature(
      icon: Icons.cloud_outlined,
      title: 'API REST',
      detail:
          'Consulta el clima actual mediante Open-Meteo para planificar el cuidado.',
    ),
    ProjectFeature(
      icon: Icons.location_on_outlined,
      title: 'GPS y mapa',
      detail:
          'Obtiene ubicación con autorización del cliente y la muestra en un mapa.',
    ),
    ProjectFeature(
      icon: Icons.storage_outlined,
      title: 'Persistencia',
      detail:
          'El perfil, tema y experiencia inicial se guardan localmente en el dispositivo.',
    ),
    ProjectFeature(
      icon: Icons.health_and_safety_outlined,
      title: 'Manejo de estados',
      detail:
          'La interfaz comunica carga, datos disponibles, error, reintento y dato de respaldo.',
    ),
  ];
}
