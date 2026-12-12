class L {
  const L(this.ar);

  final bool ar;

  String get appTitle => ar ? 'التشكيلة XI' : 'XI Lineup';
  String get tagline => ar ? 'ابنِ تشكيلتك واطلع بالبوستر' : 'Build your XI, export the poster';
  String get myTeams => ar ? 'فرقي' : 'My teams';
  String get newTeam => ar ? 'فريق جديد' : 'New team';
  String get noTeams => ar ? 'لسه مفيش فرق' : 'No teams yet';
  String get noTeamsHint =>
      ar ? 'اضغط "فريق جديد" وابدأ حط اللاعيبة في الملعب' : 'Tap "New team" and start filling the pitch';
  String get formation => ar ? 'الخطة' : 'Formation';
  String get squad => ar ? 'قائمة اللاعبين' : 'Squad';
  String get poster => ar ? 'بوستر التشكيلة' : 'Matchday poster';
  String get addPlayer => ar ? 'إضافة لاعب' : 'Add player';
  String get editPlayer => ar ? 'تعديل اللاعب' : 'Edit player';
  String get playerName => ar ? 'اسم اللاعب' : 'Player name';
  String get number => ar ? 'الرقم' : 'Number';
  String get position => ar ? 'المركز' : 'Position';
  String get photo => ar ? 'الصورة' : 'Photo';
  String get fromGallery => ar ? 'من المعرض' : 'Gallery';
  String get fromCamera => ar ? 'كاميرا' : 'Camera';
  String get removePhoto => ar ? 'إزالة الصورة' : 'Remove photo';
  String get save => ar ? 'حفظ' : 'Save';
  String get cancel => ar ? 'إلغاء' : 'Cancel';
  String get delete => ar ? 'حذف' : 'Delete';
  String get deleteTeam => ar ? 'حذف الفريق؟' : 'Delete team?';
  String get deletePlayer => ar ? 'حذف اللاعب؟' : 'Delete player?';
  String get deleteTeamBody =>
      ar ? 'الفريق هيتشال من قائمتك نهائي.' : 'This team will be removed from your list.';
  String get bench => ar ? 'البدلاء' : 'Substitutes';
  String get startingXI => ar ? 'التشكيلة الأساسية' : 'Starting XI';
  String get share => ar ? 'مشاركة البوستر' : 'Share poster';
  String get shareText => ar ? 'التشكيلة بتاعتي' : 'My starting XI';
  String get teamName => ar ? 'اسم الفريق' : 'Team name';
  String get renameTeam => ar ? 'اسم الفريق' : 'Team name';
  String get kit => ar ? 'طقم الفريق' : 'Kit';
  String get emptyPitchHint =>
      ar ? 'اسحب لاعب من البدلاء وحطه في مكان في الملعب' : 'Drag a player from the bench onto the pitch';
  String get emptySquadHint =>
      ar ? 'ضيف لاعيبة الأول، وبعدين رتبهم في الملعب' : 'Add players first, then arrange them on the pitch';
  String get players => ar ? 'لاعبين' : 'players';
  String get saved => ar ? 'اتحفظ' : 'Saved';
  String get onPitch => ar ? 'في التشكيلة' : 'In the XI';
  String get onBench => ar ? 'على البدلاء' : 'On the bench';
  String get putInXI => ar ? 'حطه في التشكيلة' : 'Put in the XI';
  String get sendToBench => ar ? 'شيله من الملعب' : 'Send to bench';
  String get english => ar ? 'English' : 'العربية';
  String get teams => ar ? 'فرق' : 'teams';
  String get exportFailed => ar ? 'مقدرتش أعمل البوستر' : 'Could not build the poster';
  String get generatedBy => ar ? 'التشكيلة XI' : 'XI LINEUP';
  String get nameRequired => ar ? 'اكتب اسم اللاعب' : 'Enter a player name';
  String get numberTaken => ar ? 'الرقم ده مستخدم' : 'That number is taken';
  String get selectPlayer => ar ? 'اختار لاعب' : 'Pick a player';
  String get tapSlotHint => ar ? 'دوس على أي مكان فاضي تحط لاعب' : 'Tap an empty slot to place a player';
  String get done => ar ? 'تم' : 'Done';
  String get xiReady => ar ? 'التشكيلة كاملة' : 'XI complete';
  String get xiMissing => ar ? 'ناقص' : 'Missing';

  String missingCount(int n) => ar ? 'ناقص $n لاعب' : '$n missing';
  String playerCount(int n) => ar ? '$n لاعب' : '$n players';
}
