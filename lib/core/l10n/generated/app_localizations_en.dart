// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navCatalog => 'Catalog';

  @override
  String get navComposer => 'Create';

  @override
  String get navCollection => 'Collection';

  @override
  String get navProfile => 'Profile';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String get remove => 'Remove';

  @override
  String get logIn => 'Log in';

  @override
  String get signUp => 'Create account';

  @override
  String get newDesign => 'New design';

  @override
  String get notSaved => 'Not saved';

  @override
  String get color => 'Color';

  @override
  String get designName => 'Design name';

  @override
  String slotName(int n) {
    return 'Design Slot $n';
  }

  @override
  String slotLabel(int n) {
    return 'Slot $n';
  }

  @override
  String slotUsage(int used, int capacity) {
    return '$used/$capacity slots';
  }

  @override
  String get priceDisclaimer =>
      'Simulated reference pricing only — not checkout or final commercial offer.';

  @override
  String get referenceNotice =>
      'Digital design reference only — not checkout, live stock, or physical fit guarantee.';

  @override
  String get changeFailed => 'The change was not saved. Try again in a moment.';

  @override
  String get loading => 'Getting the catalog ready…';

  @override
  String get blockedTitle => 'The catalog cannot be opened';

  @override
  String get blockedBody =>
      'The catalog data is incomplete, so you cannot start a design yet. Try loading it again.';

  @override
  String get retry => 'Try again';

  @override
  String get serverProblemBanner =>
      'The server is having problems. The data shown is sample data and prices may differ.';

  @override
  String get serverProblemRetry => 'Try again';

  @override
  String get serverUnavailableMessage =>
      'The server is having problems. Please try again later.';

  @override
  String get heroWindow => 'orbié bag charm';

  @override
  String get heroBadge => 'Base, chain, charm';

  @override
  String get stickerMix => 'Mix it your way';

  @override
  String get stickerCute => 'So cute';

  @override
  String get heroTitle => 'Make your own bag charm';

  @override
  String get heroBody =>
      'Pick a base, a chain, and charms, then change their colors. The simulated total updates as you go.';

  @override
  String get startCreating => 'Start creating';

  @override
  String get viewCatalog => 'View catalog';

  @override
  String get continueDesign => 'Continue your design';

  @override
  String priceNotSaved(String price) {
    return '$price, not saved';
  }

  @override
  String get ribbon1 => 'Make your own';

  @override
  String get ribbon2 => 'Switch the colors';

  @override
  String get ribbon3 => 'Hang it on your bag';

  @override
  String get howTitle => 'How it works';

  @override
  String get how1Title => 'Pick a base';

  @override
  String get how1Body =>
      'The base hooks onto your bag. Pick a shape and color that match.';

  @override
  String get how2Title => 'Add a chain and charms';

  @override
  String get how2Body =>
      'One chain holds up to 14 charms, depending on its length.';

  @override
  String get how3Title => 'Save your design';

  @override
  String get how3Body => 'You can save 5 designs on this device.';

  @override
  String get pickedCharms => 'Picked charms';

  @override
  String get faqTitle => 'Common questions';

  @override
  String get faq1Q => 'Do I need an account first?';

  @override
  String get faq1A =>
      'No. You can create, save designs, and view the catalog without an account.';

  @override
  String get faq2Q => 'Where are my designs saved?';

  @override
  String get faq2A =>
      'On this device, up to 5 designs. They do not move to another phone, and they are lost if you clear the app data.';

  @override
  String get faq3Q => 'Are these real prices?';

  @override
  String get faq3A =>
      'No. The prices here are simulated, and you cannot order through this app yet.';

  @override
  String get faq4Q => 'Do the pictures match the real items?';

  @override
  String get faq4A =>
      'Not exactly. The pictures are illustrations. The catalog lists the size of each component.';

  @override
  String get ctaTitle => 'Ready to make your own charm?';

  @override
  String get ctaBody => 'Start with one base, then hang your favorite charms.';

  @override
  String catalogBody(int n) {
    return 'There are $n components and an automatic jump ring. Tap a component to see its colors and size.';
  }

  @override
  String get ringBody =>
      'This card is the 10 mm ring for the base-to-chain link. A 6 mm charm ring is added automatically and follows its color; LICHÉRA charms use a 10 mm ring.';

  @override
  String get filterAll => 'All';

  @override
  String get roleBase => 'Base';

  @override
  String get roleChain => 'Chain';

  @override
  String get roleCharm => 'Charm';

  @override
  String get priceEach => 'Simulated price each';

  @override
  String get useInDesign => 'Use in my design';

  @override
  String get addToDesign => 'Add to my design';

  @override
  String get material => 'Material';

  @override
  String get size => 'Size';

  @override
  String get holds => 'Holds';

  @override
  String holdsCharms(int n) {
    return '$n charms';
  }

  @override
  String get illustrationNote =>
      'The picture is an illustration. The shape and color of the real item may differ.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundBody => 'The address is wrong or the page has moved.';

  @override
  String get goHome => 'Go to home';

  @override
  String get statusClean => 'No changes yet';

  @override
  String get statusSaved => 'Saved';

  @override
  String get startOver => 'Start over';

  @override
  String get startedOver => 'Your design is back to the start.';

  @override
  String get componentType => 'Component type';

  @override
  String get inUse => 'In use';

  @override
  String inUseCount(int n) {
    return '$n in use';
  }

  @override
  String holdsCount(int n) {
    return 'Holds $n charms';
  }

  @override
  String cardSelected(String name) {
    return '$name selected. Not added yet.';
  }

  @override
  String get addCharm => '+ Add Charm';

  @override
  String get swapBase => 'Swap Base';

  @override
  String get swapChain => 'Swap Chain';

  @override
  String charmFixed(int n, String color) {
    return 'Slot $n. Only comes in $color.';
  }

  @override
  String get chainEmpty =>
      'Your chain is ready. Pick your favorite charm to start building!';

  @override
  String get pickCharm => 'Pick a charm to hang on the chain.';

  @override
  String get simulatedPrice => 'Simulated price';

  @override
  String get saveDesign => 'Save design';

  @override
  String get viewDetails => 'View details';

  @override
  String get activeComposition => 'Active composition';

  @override
  String get total => 'Simulated total';

  @override
  String get compositionArt => 'Charm illustration';

  @override
  String get rejectFull => 'No free digital slot. Design unchanged.';

  @override
  String rejectShort(int capacity, int used) {
    return 'Target chain only has $capacity digital slots; $used charms attached. Design unchanged.';
  }

  @override
  String get rejectStructural =>
      'This part always stays on. You can change its type or color.';

  @override
  String get rejectInvalid => 'This choice is not in the catalog.';

  @override
  String get rejectRestore =>
      'Design version or identity mismatch. Your current design is preserved.';

  @override
  String get designNameHint => 'Example: School bag';

  @override
  String designNameTooLong(int n) {
    return 'Design names can have up to $n characters.';
  }

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get saveAsNew => 'Save as New Design';

  @override
  String get orSaveCopy => 'Or save a copy under another name.';

  @override
  String get nothingToSave => 'There are no changes to save.';

  @override
  String collectionFull(int n) {
    return 'Your collection already has $n designs. Pick one to replace. The old design cannot be restored.';
  }

  @override
  String get replaceDesign => 'Replace this design';

  @override
  String get pickReplace => 'Pick the design to replace.';

  @override
  String overwriteTitle(int n) {
    return 'Replace the design in Slot $n?';
  }

  @override
  String overwriteBody(String name) {
    return '\"$name\" will be replaced with your current design.';
  }

  @override
  String get replace => 'Replace';

  @override
  String designSaved(int n) {
    return 'Design saved in Slot $n.';
  }

  @override
  String get view => 'View';

  @override
  String get saving => 'Saving…';

  @override
  String collectionCount(int n, int max) {
    return '$n of $max designs saved on this device';
  }

  @override
  String designOptions(String name) {
    return 'Options for $name';
  }

  @override
  String openDesign(String name) {
    return 'Open $name';
  }

  @override
  String get openInComposer => 'Open in Create';

  @override
  String get rename => 'Rename';

  @override
  String get deleteDesign => 'Delete design';

  @override
  String get newTile => 'New design';

  @override
  String get collectionEmptyTitle => 'No saved designs on this device yet.';

  @override
  String collectionEmptyBody(int n) {
    return 'Create your first charm, then tap Save design. Your collection holds $n designs.';
  }

  @override
  String get saveName => 'Save name';

  @override
  String get renamed => 'Design renamed.';

  @override
  String get deleteTitle => 'Delete this design?';

  @override
  String deleteBody(int n, String name) {
    return 'Slot $n, \"$name\", will be deleted from this device.';
  }

  @override
  String get designDeleted => 'Design deleted.';

  @override
  String get cannotOpen => 'Cannot be opened';

  @override
  String get dirtyTitle => 'Your current design is not saved';

  @override
  String get dirtyBody =>
      'If you continue, the changes on the Create screen will be lost.';

  @override
  String get continueWithoutSaving => 'Continue without saving';

  @override
  String get saveFirst => 'Save first';

  @override
  String get loginBody => 'Optional. Your designs are saved without it.';

  @override
  String get signUpBody => 'Optional, for your name and profile picture.';

  @override
  String get name => 'Name';

  @override
  String get nameHint => 'What we should call you';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'name@email.com';

  @override
  String get password => 'Password';

  @override
  String get passwordRule => 'At least 8 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get consent =>
      'I agree that my name and email are stored on this device.';

  @override
  String get demoTitle => 'This is a demo account.';

  @override
  String get demoBody =>
      'The password is not stored and not checked. Do not use your real password.';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get errName => 'Enter your name first.';

  @override
  String get errNameLong => 'Names can have up to 40 characters.';

  @override
  String get errEmail => 'Enter a full email, for example name@email.com.';

  @override
  String get errEmailTaken =>
      'This email is already registered. Log in with it.';

  @override
  String get errEmailUnknown =>
      'This email is not registered on this device. Create an account first.';

  @override
  String get errPassword => 'Passwords need at least 8 characters.';

  @override
  String get errConsent => 'Tick the box to create an account.';

  @override
  String get alreadyIn => 'You are logged in';

  @override
  String alreadyInBody(String name) {
    return 'Current account: $name. Log out from Profile first to use another account.';
  }

  @override
  String get openProfile => 'Open profile';

  @override
  String profileCount(int n, int max) {
    return '$n of $max designs saved';
  }

  @override
  String get account => 'Account';

  @override
  String get display => 'Display';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get myCollection => 'My collection';

  @override
  String get language => 'Language';

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get reduceMotionBody => 'Turn off charm and sheet motion';

  @override
  String get help => 'Help';

  @override
  String get logOut => 'Log out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get passLabel => 'ORBIÉ PASS';

  @override
  String get guestTitle => 'You are not logged in';

  @override
  String get guestBody =>
      'An account is optional. Your designs are saved on this device either way.';

  @override
  String get profilePicture => 'Profile picture';

  @override
  String get saveProfile => 'Save profile';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get loggedOut => 'You are logged out.';

  @override
  String get logOutTitle => 'Log out?';

  @override
  String get logOutBody => 'Your designs stay in Collection on this device.';

  @override
  String get deleteAccountTitle => 'Delete account?';

  @override
  String get deleteAccountBody =>
      'Your name, email, and profile picture will be deleted. This cannot be undone. Designs in Collection stay.';

  @override
  String get accountDeleted => 'Your account is deleted.';

  @override
  String get help1Q => 'Where are my designs saved?';

  @override
  String get help1A =>
      'On the device you are using now. They do not show up on another phone, and they are lost if you clear the app data.';

  @override
  String get help2Q => 'Are the prices real?';

  @override
  String get help2A =>
      'No. Prices are simulated so you can compare designs. You cannot buy charms here.';

  @override
  String get help3Q => 'Why are the pictures illustrations?';

  @override
  String get help3A =>
      'The phone version uses 2D pictures to stay light. Shapes and sizes may differ from the real items.';

  @override
  String get help4Q => 'What if I forget my password?';

  @override
  String get help4A =>
      'This is a demo account, so the password is not checked. Log in with the same email and any password of at least 8 characters.';

  @override
  String get savedDesignsTitle => 'Saved designs';

  @override
  String get roleConnector => 'Jump Ring';

  @override
  String get starter => 'Starter';

  @override
  String charmSlots(int n) {
    return '$n charm slots';
  }

  @override
  String cardColors(int n, String color) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n colors',
      one: '1 color',
    );
    return '$_temp0, default $color';
  }

  @override
  String get rolesTitle => 'Four roles in your design';

  @override
  String get roleBaseBody => 'The main hook, center of the orbit';

  @override
  String get roleConnectorBody =>
      'Links the base and the chain; charm rings follow its color automatically';

  @override
  String roleChainBody(String slots) {
    return 'The hanging line with $slots slots';
  }

  @override
  String roleCharmBody(String color) {
    return 'A personal accent in $color';
  }

  @override
  String orLast(String items, String last) {
    return '$items, or $last';
  }

  @override
  String get availableColors => 'Available colors';

  @override
  String get viewInCatalog => 'View in catalog';

  @override
  String get pricesTitle => 'Reference price details';

  @override
  String get starterDesign => 'Starter design';

  @override
  String slotsFilled(int used, int capacity) {
    return '$used of $capacity slots filled';
  }

  @override
  String get priceNote =>
      'Simulated reference pricing only, not checkout or a final commercial offer.';

  @override
  String connectorColor(String color) {
    return 'Jump Ring: $color';
  }

  @override
  String charmRingAggregate(String size, int count) {
    return 'Charm ring $size ×$count';
  }

  @override
  String get change => 'Change';

  @override
  String get slogan => 'Design your orbit, wear your style.';

  @override
  String get aboutTitle => 'About ORBIÉ';

  @override
  String get aboutBody =>
      'ORBIÉ is a modular bag charm accessory brand. You put the base, chain, and charms together yourself. Prices and pictures in this app are digital references.';

  @override
  String brandInstagram(String handle) {
    return 'Instagram $handle';
  }

  @override
  String copyValue(String value) {
    return 'Copy $value';
  }

  @override
  String get copied => 'Copied';

  @override
  String get copyright => '© 2026 ORBIÉ';
}
