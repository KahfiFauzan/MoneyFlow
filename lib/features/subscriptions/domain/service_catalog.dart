class ServicePreset {
  const ServicePreset(this.id, this.name, this.category);
  final String id, name, category;
}

const serviceCatalog = [
  ServicePreset('youtube', 'YouTube Premium', 'Hiburan'),
  ServicePreset('netflix', 'Netflix', 'Hiburan'),
  ServicePreset('spotify', 'Spotify', 'Hiburan'),
  ServicePreset('apple', 'Apple One', 'Hiburan'),
  ServicePreset('icloud', 'iCloud+', 'Penyimpanan'),
  ServicePreset('google-one', 'Google One', 'Penyimpanan'),
  ServicePreset('chatgpt', 'ChatGPT', 'Produktivitas'),
  ServicePreset('claude', 'Claude', 'Produktivitas'),
  ServicePreset('canva', 'Canva Pro', 'Produktivitas'),
  ServicePreset('adobe', 'Adobe Creative Cloud', 'Produktivitas'),
  ServicePreset('microsoft', 'Microsoft 365', 'Produktivitas'),
  ServicePreset('github', 'GitHub Copilot', 'Produktivitas'),
  ServicePreset('internet', 'Internet rumah', 'Tagihan'),
  ServicePreset('electricity', 'Listrik', 'Tagihan'),
  ServicePreset('custom', 'Layanan lain', 'Lainnya'),
];

ServicePreset? serviceById(String id) => serviceCatalog.where((s) => s.id == id).firstOrNull;
