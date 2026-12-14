/// Certifications bundled with the app. Each id maps to an asset folder
/// `assets/data/certifications/<id with - replaced by _>/`.
class CertOption {
  final String id;
  final String code;
  final String title;

  const CertOption(this.id, this.code, this.title);
}

const defaultCertificationId = 'az-900';

const certCatalog = <CertOption>[
  CertOption('az-900', 'AZ-900', 'Microsoft Azure Fundamentals'),
  CertOption('cpsa-f', 'CPSA-F', 'iSAQB Software Architecture Foundation'),
];
