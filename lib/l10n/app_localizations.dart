/// Static French localization strings for Paynala Facture.
///
/// Simple string map approach for a single-locale app.
/// All UI-visible text lives here.
library;

class S {
  S._();

  // ── App ───────────────────────────────────────────────────────────────
  static const String appName = 'Paynala Facture';
  static const String appTagline = 'Facturation simplifi\u00E9e pour professionnels';

  // ── Generic ───────────────────────────────────────────────────────────
  static const String ok = 'OK';
  static const String cancel = 'Annuler';
  static const String save = 'Enregistrer';
  static const String delete = 'Supprimer';
  static const String edit = 'Modifier';
  static const String add = 'Ajouter';
  static const String create = 'Cr\u00E9er';
  static const String close = 'Fermer';
  static const String back = 'Retour';
  static const String next = 'Suivant';
  static const String previous = 'Pr\u00E9c\u00E9dent';
  static const String confirm = 'Confirmer';
  static const String search = 'Rechercher';
  static const String filter = 'Filtrer';
  static const String sort = 'Trier';
  static const String refresh = 'Actualiser';
  static const String retry = 'R\u00E9essayer';
  static const String yes = 'Oui';
  static const String no = 'Non';
  static const String loading = 'Chargement...';
  static const String noData = 'Aucune donn\u00E9e';
  static const String noResults = 'Aucun r\u00E9sultat';
  static const String seeAll = 'Voir tout';
  static const String more = 'Plus';
  static const String less = 'Moins';
  static const String share = 'Partager';
  static const String download = 'T\u00E9l\u00E9charger';
  static const String print = 'Imprimer';
  static const String duplicate = 'Dupliquer';
  static const String archive = 'Archiver';
  static const String restore = 'Restaurer';
  static const String selectAll = 'Tout s\u00E9lectionner';
  static const String deselectAll = 'Tout d\u00E9s\u00E9lectionner';
  static const String apply = 'Appliquer';
  static const String reset = 'R\u00E9initialiser';

  // ── Auth ──────────────────────────────────────────────────────────────
  static const String login = 'Connexion';
  static const String logout = 'D\u00E9connexion';
  static const String register = 'Cr\u00E9er un compte';
  static const String email = 'Adresse e-mail';
  static const String password = 'Mot de passe';
  static const String confirmPassword = 'Confirmer le mot de passe';
  static const String forgotPassword = 'Mot de passe oubli\u00E9 ?';
  static const String resetPassword = 'R\u00E9initialiser le mot de passe';
  static const String newPassword = 'Nouveau mot de passe';
  static const String currentPassword = 'Mot de passe actuel';
  static const String changePassword = 'Changer le mot de passe';
  static const String loginButton = 'Se connecter';
  static const String registerButton = "S'inscrire";
  static const String sendResetLink = 'Envoyer le lien';
  static const String loginSubtitle = 'Connectez-vous \u00E0 votre compte';
  static const String registerSubtitle = 'Cr\u00E9ez votre compte professionnel';
  static const String resetPasswordSubtitle = 'Entrez votre e-mail pour recevoir un lien de r\u00E9initialisation';
  static const String noAccount = 'Pas encore de compte ?';
  static const String hasAccount = 'D\u00E9j\u00E0 un compte ?';
  static const String logoutConfirm = '\u00CAtes-vous s\u00FBr de vouloir vous d\u00E9connecter ?';
  static const String resetEmailSent = 'Un lien de r\u00E9initialisation a \u00E9t\u00E9 envoy\u00E9 \u00E0 votre adresse e-mail.';
  static const String welcomeBack = 'Bon retour !';
  static const String firstName = 'Pr\u00E9nom';
  static const String lastName = 'Nom';
  static const String fullName = 'Nom complet';

  // ── Dashboard ─────────────────────────────────────────────────────────
  static const String dashboard = 'Tableau de bord';
  static const String overview = 'Vue d\'ensemble';
  static const String revenue = 'Chiffre d\'affaires';
  static const String revenueThisMonth = 'CA du mois';
  static const String revenueThisYear = 'CA de l\'ann\u00E9e';
  static const String totalOutstanding = 'Total impay\u00E9';
  static const String overdueAmount = 'Montant en retard';
  static const String invoicesPending = 'Factures en attente';
  static const String quotesPending = 'Devis en attente';
  static const String recentActivity = 'Activit\u00E9 r\u00E9cente';
  static const String quickActions = 'Actions rapides';
  static const String newInvoice = 'Nouvelle facture';
  static const String newQuote = 'Nouveau devis';
  static const String newClient = 'Nouveau client';
  static const String topClients = 'Meilleurs clients';
  static const String monthlyRevenue = 'Revenus mensuels';
  static const String paymentsDue = 'Paiements attendus';
  static const String thisWeek = 'Cette semaine';
  static const String thisMonth = 'Ce mois';
  static const String thisYear = 'Cette ann\u00E9e';
  static const String lastMonth = 'Mois dernier';
  static const String last30Days = '30 derniers jours';
  static const String last90Days = '90 derniers jours';
  static const String last12Months = '12 derniers mois';
  static const String customPeriod = 'P\u00E9riode personnalis\u00E9e';

  // ── Clients ───────────────────────────────────────────────────────────
  static const String clients = 'Clients';
  static const String client = 'Client';
  static const String addClient = 'Ajouter un client';
  static const String editClient = 'Modifier le client';
  static const String deleteClient = 'Supprimer le client';
  static const String clientDetails = 'D\u00E9tails du client';
  static const String clientName = 'Nom du client';
  static const String companyName = 'Raison sociale';
  static const String contactName = 'Nom du contact';
  static const String phone = 'T\u00E9l\u00E9phone';
  static const String address = 'Adresse';
  static const String city = 'Ville';
  static const String postalCode = 'Code postal';
  static const String country = 'Pays';
  static const String website = 'Site web';
  static const String notes = 'Notes';
  static const String clientType = 'Type de client';
  static const String individual = 'Particulier';
  static const String company = 'Entreprise';
  static const String siret = 'SIRET';
  static const String siren = 'SIREN';
  static const String vatNumber = 'Num\u00E9ro de TVA';
  static const String totalBilled = 'Total factur\u00E9';
  static const String totalPaid = 'Total pay\u00E9';
  static const String balance = 'Solde';
  static const String noClients = 'Aucun client';
  static const String noClientsSubtitle = 'Ajoutez votre premier client pour commencer.';
  static const String deleteClientConfirm = '\u00CAtes-vous s\u00FBr de vouloir supprimer ce client ? Cette action est irr\u00E9versible.';
  static const String clientSaved = 'Client enregistr\u00E9 avec succ\u00E8s.';
  static const String clientDeleted = 'Client supprim\u00E9.';
  static const String searchClients = 'Rechercher un client...';

  // ── Catalogue ─────────────────────────────────────────────────────────
  static const String catalog = 'Catalogue';
  static const String products = 'Produits';
  static const String services = 'Services';
  static const String product = 'Produit';
  static const String service = 'Service';
  static const String addProduct = 'Ajouter un produit';
  static const String addService = 'Ajouter un service';
  static const String editProduct = 'Modifier le produit';
  static const String editService = 'Modifier le service';
  static const String itemName = 'D\u00E9signation';
  static const String description = 'Description';
  static const String unitPrice = 'Prix unitaire';
  static const String unit = 'Unit\u00E9';
  static const String taxRate = 'Taux de TVA';
  static const String reference = 'R\u00E9f\u00E9rence';
  static const String category = 'Cat\u00E9gorie';
  static const String categories = 'Cat\u00E9gories';
  static const String addCategory = 'Ajouter une cat\u00E9gorie';
  static const String noCatalogItems = 'Aucun article dans le catalogue';
  static const String noCatalogItemsSubtitle = 'Ajoutez des produits ou services pour les utiliser dans vos documents.';
  static const String catalogItemSaved = 'Article enregistr\u00E9 avec succ\u00E8s.';
  static const String catalogItemDeleted = 'Article supprim\u00E9.';
  static const String searchCatalog = 'Rechercher dans le catalogue...';

  // ── Units ─────────────────────────────────────────────────────────────
  static const String unitPiece = 'Pi\u00E8ce';
  static const String unitHour = 'Heure';
  static const String unitDay = 'Jour';
  static const String unitKg = 'Kg';
  static const String unitMeter = 'M\u00E8tre';
  static const String unitLiter = 'Litre';
  static const String unitSquareMeter = 'm\u00B2';
  static const String unitForfait = 'Forfait';
  static const String unitLot = 'Lot';

  // ── Quotes ────────────────────────────────────────────────────────────
  static const String quotes = 'Devis';
  static const String quote = 'Devis';
  static const String addQuote = 'Cr\u00E9er un devis';
  static const String editQuote = 'Modifier le devis';
  static const String quoteDetails = 'D\u00E9tails du devis';
  static const String quoteNumber = 'N\u00B0 de devis';
  static const String quoteDate = 'Date du devis';
  static const String validUntil = 'Valide jusqu\'au';
  static const String validityDays = 'Jours de validit\u00E9';
  static const String convertToInvoice = 'Convertir en facture';
  static const String quoteAccepted = 'Devis accept\u00E9';
  static const String quoteDeclined = 'Devis refus\u00E9';
  static const String quoteExpired = 'Devis expir\u00E9';
  static const String sendQuote = 'Envoyer le devis';
  static const String noQuotes = 'Aucun devis';
  static const String noQuotesSubtitle = 'Cr\u00E9ez votre premier devis.';
  static const String quoteSaved = 'Devis enregistr\u00E9 avec succ\u00E8s.';
  static const String quoteDeleted = 'Devis supprim\u00E9.';
  static const String quoteConverted = 'Devis converti en facture.';
  static const String searchQuotes = 'Rechercher un devis...';
  static const String markAccepted = 'Marquer comme accept\u00E9';
  static const String markDeclined = 'Marquer comme refus\u00E9';

  // ── Invoices ──────────────────────────────────────────────────────────
  static const String invoices = 'Factures';
  static const String invoice = 'Facture';
  static const String addInvoice = 'Cr\u00E9er une facture';
  static const String editInvoice = 'Modifier la facture';
  static const String invoiceDetails = 'D\u00E9tails de la facture';
  static const String invoiceNumber = 'N\u00B0 de facture';
  static const String invoiceDate = 'Date de facturation';
  static const String dueDate = 'Date d\'\u00E9ch\u00E9ance';
  static const String paymentTerms = 'Conditions de paiement';
  static const String paymentTermDays = 'D\u00E9lai de paiement (jours)';
  static const String sendInvoice = 'Envoyer la facture';
  static const String markAsSent = 'Marquer comme envoy\u00E9e';
  static const String markAsPaid = 'Marquer comme pay\u00E9e';
  static const String recordPayment = 'Enregistrer un paiement';
  static const String createCreditNote = 'Cr\u00E9er un avoir';
  static const String noInvoices = 'Aucune facture';
  static const String noInvoicesSubtitle = 'Cr\u00E9ez votre premi\u00E8re facture.';
  static const String invoiceSaved = 'Facture enregistr\u00E9e avec succ\u00E8s.';
  static const String invoiceDeleted = 'Facture supprim\u00E9e.';
  static const String invoiceSent = 'Facture envoy\u00E9e.';
  static const String searchInvoices = 'Rechercher une facture...';

  // ── Document lines ────────────────────────────────────────────────────
  static const String lines = 'Lignes';
  static const String addLine = 'Ajouter une ligne';
  static const String editLine = 'Modifier la ligne';
  static const String removeLine = 'Supprimer la ligne';
  static const String quantity = 'Quantit\u00E9';
  static const String discount = 'Remise';
  static const String discountPercent = 'Remise (%)';
  static const String discountAmount = 'Montant de la remise';
  static const String lineTotal = 'Total ligne';
  static const String fromCatalog = 'Depuis le catalogue';
  static const String freeEntry = 'Saisie libre';
  static const String noLines = 'Aucune ligne ajout\u00E9e';
  static const String noLinesSubtitle = 'Ajoutez des articles \u00E0 ce document.';

  // ── Totals ────────────────────────────────────────────────────────────
  static const String subtotal = 'Sous-total HT';
  static const String totalHT = 'Total HT';
  static const String totalTVA = 'Total TVA';
  static const String totalTTC = 'Total TTC';
  static const String grandTotal = 'Montant total';
  static const String globalDiscount = 'Remise globale';
  static const String deposit = 'Acompte';
  static const String depositPercent = 'Acompte (%)';
  static const String depositAmount = 'Montant de l\'acompte';
  static const String amountDue = 'Reste \u00E0 payer';
  static const String amountPaid = 'Montant pay\u00E9';

  // ── Statuses ──────────────────────────────────────────────────────────
  static const String statusDraft = 'Brouillon';
  static const String statusSent = 'Envoy\u00E9e';
  static const String statusViewed = 'Consult\u00E9e';
  static const String statusPartiallyPaid = 'Partiellement pay\u00E9e';
  static const String statusPaid = 'Pay\u00E9e';
  static const String statusOverdue = 'En retard';
  static const String statusCancelled = 'Annul\u00E9e';
  static const String statusAccepted = 'Accept\u00E9';
  static const String statusDeclined = 'Refus\u00E9';
  static const String statusExpired = 'Expir\u00E9';
  static const String allStatuses = 'Tous les statuts';

  // ── Payments ──────────────────────────────────────────────────────────
  static const String payments = 'Paiements';
  static const String payment = 'Paiement';
  static const String addPayment = 'Ajouter un paiement';
  static const String editPayment = 'Modifier le paiement';
  static const String paymentDate = 'Date du paiement';
  static const String paymentAmount = 'Montant';
  static const String paymentMethod = 'Mode de paiement';
  static const String paymentReference = 'R\u00E9f\u00E9rence';
  static const String paymentNote = 'Note';
  static const String noPayments = 'Aucun paiement';
  static const String noPaymentsSubtitle = 'Aucun paiement enregistr\u00E9.';
  static const String paymentSaved = 'Paiement enregistr\u00E9.';
  static const String paymentDeleted = 'Paiement supprim\u00E9.';
  static const String fullPayment = 'Paiement int\u00E9gral';
  static const String partialPayment = 'Paiement partiel';

  // ── Payment methods ───────────────────────────────────────────────────
  static const String cash = 'Esp\u00E8ces';
  static const String bankTransfer = 'Virement bancaire';
  static const String check = 'Ch\u00E8que';
  static const String mobileMoney = 'Mobile Money';
  static const String creditCard = 'Carte bancaire';
  static const String orangeMoney = 'Orange Money';
  static const String mtnMoMo = 'MTN Mobile Money';
  static const String otherMethod = 'Autre';

  // ── Settings ──────────────────────────────────────────────────────────
  static const String settings = 'Param\u00E8tres';
  static const String generalSettings = 'G\u00E9n\u00E9ral';
  static const String businessInfo = 'Informations de l\'entreprise';
  static const String businessName = 'Nom de l\'entreprise';
  static const String businessLogo = 'Logo';
  static const String businessAddress = 'Adresse de l\'entreprise';
  static const String businessEmail = 'E-mail de l\'entreprise';
  static const String businessPhone = 'T\u00E9l\u00E9phone de l\'entreprise';
  static const String invoiceSettings = 'Param\u00E8tres de facturation';
  static const String defaultCurrency = 'Devise par d\u00E9faut';
  static const String defaultTaxRate = 'Taux de TVA par d\u00E9faut';
  static const String defaultPaymentTerms = 'D\u00E9lai de paiement par d\u00E9faut';
  static const String invoicePrefix = 'Pr\u00E9fixe facture';
  static const String quotePrefix = 'Pr\u00E9fixe devis';
  static const String nextInvoiceNumber = 'Prochain n\u00B0 de facture';
  static const String nextQuoteNumber = 'Prochain n\u00B0 de devis';
  static const String legalMentions = 'Mentions l\u00E9gales';
  static const String paymentInstructions = 'Instructions de paiement';
  static const String footerNote = 'Note de bas de page';
  static const String appearance = 'Apparence';
  static const String darkMode = 'Mode sombre';
  static const String language = 'Langue';
  static const String notifications = 'Notifications';
  static const String account = 'Compte';
  static const String profile = 'Profil';
  static const String security = 'S\u00E9curit\u00E9';
  static const String dataExport = 'Exporter les donn\u00E9es';
  static const String about = '\u00C0 propos';
  static const String version = 'Version';
  static const String termsOfService = 'Conditions d\'utilisation';
  static const String privacyPolicy = 'Politique de confidentialit\u00E9';
  static const String support = 'Support';
  static const String settingsSaved = 'Param\u00E8tres enregistr\u00E9s.';
  static const String signature = 'Signature';
  static const String bankDetails = 'Coordonn\u00E9es bancaires';
  static const String bankName = 'Nom de la banque';
  static const String iban = 'IBAN';
  static const String bic = 'BIC / SWIFT';
  static const String accountHolder = 'Titulaire du compte';

  // ── PDF ───────────────────────────────────────────────────────────────
  static const String generatePdf = 'G\u00E9n\u00E9rer le PDF';
  static const String previewPdf = 'Aper\u00E7u PDF';
  static const String sharePdf = 'Partager le PDF';
  static const String pdfGenerated = 'PDF g\u00E9n\u00E9r\u00E9 avec succ\u00E8s.';

  // ── Confirmation / Dialogs ────────────────────────────────────────────
  static const String deleteConfirmTitle = 'Confirmer la suppression';
  static const String deleteConfirmMessage = '\u00CAtes-vous s\u00FBr de vouloir supprimer cet \u00E9l\u00E9ment ? Cette action est irr\u00E9versible.';
  static const String unsavedChanges = 'Modifications non enregistr\u00E9es';
  static const String unsavedChangesMessage = 'Vous avez des modifications non enregistr\u00E9es. Voulez-vous les abandonner ?';
  static const String discard = 'Abandonner';
  static const String continueEditing = 'Continuer';
  static const String sendConfirm = 'Confirmer l\'envoi';

  // ── Success / Error messages ──────────────────────────────────────────
  static const String savedSuccessfully = 'Enregistr\u00E9 avec succ\u00E8s.';
  static const String deletedSuccessfully = 'Supprim\u00E9 avec succ\u00E8s.';
  static const String sentSuccessfully = 'Envoy\u00E9 avec succ\u00E8s.';
  static const String errorOccurred = 'Une erreur est survenue.';
  static const String tryAgain = 'Veuillez r\u00E9essayer.';
  static const String noInternetConnection = 'Pas de connexion Internet.';
  static const String sessionExpired = 'Session expir\u00E9e. Veuillez vous reconnecter.';

  // ── Empty states ──────────────────────────────────────────────────────
  static const String emptyDashboard = 'Bienvenue ! Commencez par cr\u00E9er votre premier client ou votre premi\u00E8re facture.';
  static const String getStarted = 'Commencer';

  // ── Date / period labels ──────────────────────────────────────────────
  static const String today = "Aujourd'hui";
  static const String yesterday = 'Hier';
  static const String tomorrow = 'Demain';
  static const String startDate = 'Date de d\u00E9but';
  static const String endDate = 'Date de fin';
  static const String period = 'P\u00E9riode';
  static const String from = 'Du';
  static const String to = 'Au';

  // ── Misc ──────────────────────────────────────────────────────────────
  static const String currency = 'Devise';
  static const String amount = 'Montant';
  static const String total = 'Total';
  static const String date = 'Date';
  static const String status = 'Statut';
  static const String actions = 'Actions';
  static const String details = 'D\u00E9tails';
  static const String summary = 'R\u00E9sum\u00E9';
  static const String history = 'Historique';
  static const String attachments = 'Pi\u00E8ces jointes';
  static const String addAttachment = 'Ajouter une pi\u00E8ce jointe';
  static const String optional = '(optionnel)';
  static const String required = '(requis)';
  static const String all = 'Tous';
  static const String active = 'Actif';
  static const String inactive = 'Inactif';
  static const String archived = 'Archiv\u00E9';
  static const String createdAt = 'Cr\u00E9\u00E9 le';
  static const String updatedAt = 'Modifi\u00E9 le';
  static const String sortBy = 'Trier par';
  static const String sortByDate = 'Par date';
  static const String sortByName = 'Par nom';
  static const String sortByAmount = 'Par montant';
  static const String sortByStatus = 'Par statut';
  static const String ascending = 'Croissant';
  static const String descending = 'D\u00E9croissant';
  static const String itemsCount = '{count} \u00E9l\u00E9ment(s)';
  static const String of_ = 'sur';

  /// Returns a formatted items count string.
  static String itemsCountFormatted(int count) =>
      '$count \u00E9l\u00E9ment${count > 1 ? "s" : ""}';

  /// Returns a formatted "page X of Y" string.
  static String pageOf(int current, int total) => 'Page $current sur $total';

  /// Returns a due-in-days string.
  static String dueInDays(int days) =>
      days == 0
          ? "Due aujourd'hui"
          : days > 0
              ? 'Due dans $days jour${days > 1 ? "s" : ""}'
              : 'En retard de ${days.abs()} jour${days.abs() > 1 ? "s" : ""}';
}
