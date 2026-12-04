class ImposterWordPair {
  final String word;
  final String imposterHintOrDecoy;
  final String category;

  const ImposterWordPair({
    required this.word,
    required this.imposterHintOrDecoy,
    required this.category,
  });
}

const Map<String, List<ImposterWordPair>> kImposterWordPacks = {
  'Mandalay Landmarks': [
    ImposterWordPair(
      word: 'ကျုံး (Mandalay Moat)',
      imposterHintOrDecoy: 'ရေပြင် / Water',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'မန္တလေးတောင် (Mandalay Hill)',
      imposterHintOrDecoy: 'မြင်ကွင်း / Scenery',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'ဦးပိန်တံတား (U Bein Bridge)',
      imposterHintOrDecoy: 'လမ်းလျှောက် / Walk',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'မဟာမြတ်မုနိဘုရား (Mahamuni Pagoda)',
      imposterHintOrDecoy: 'ဝတ်ပြု / Prayer',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'ကုသိုလ်တော်ဘုရား (Kuthodaw Pagoda)',
      imposterHintOrDecoy: 'သမိုင်း / History',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'မန္တလေးနန်းတော် (Mandalay Palace)',
      imposterHintOrDecoy: 'အဆောက်အအုံ / Structure',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'ညဈေး (Night Bazaar)',
      imposterHintOrDecoy: 'ညနေခင်း / Evening',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'ရတနာပုံဈေး (Yadanabon Diamond Plaza)',
      imposterHintOrDecoy: 'မြို့လယ် / Downtown',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'ရွှေကျောင်း (Shwenandaw Monastery)',
      imposterHintOrDecoy: 'လက်ရာ / Craft',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'ကျောက်တော်ကြီးဘုရား (Kyauktawgyi Pagoda)',
      imposterHintOrDecoy: 'ငြိမ်းချမ်းရေး / Calm',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'ဇီးချိုကုန်း / ဈေးချို (Zegyo Market)',
      imposterHintOrDecoy: 'လူစည်ကား / Crowd',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'မင်းကွန်းဘက် / ဧရာဝတီကမ်း (Irrawaddy Riverfront)',
      imposterHintOrDecoy: 'လေညင်း / Breeze',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'မန္တလေးပန်းခြံ (City Park)',
      imposterHintOrDecoy: 'အပန်းဖြေ / Leisure',
      category: 'Mandalay Landmarks',
    ),
    ImposterWordPair(
      word: 'ကျုံးအရှေ့ဘက် (East Moat Zone)',
      imposterHintOrDecoy: 'လမ်းဆုံ / Junction',
      category: 'Mandalay Landmarks',
    ),
  ],

  'Food & Tea Shops': [
    ImposterWordPair(
      word: 'လက်ဖက်ရည် (Milk Tea)',
      imposterHintOrDecoy: 'သောက်စရာ / Drink',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'မန္တလေးမုန့်တီ (Mandalay Mont Ti)',
      imposterHintOrDecoy: 'နေ့လယ်စာ / Midday Meal',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'လက်ဖက်သုပ် (Tea Leaf Salad)',
      imposterHintOrDecoy: 'စကားဝိုင်း / Hangout',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'ပဲပြုတ်နဲ့ နံပြား (Pe Byouk & Nan Pia)',
      imposterHintOrDecoy: 'မနက်ခင်း / Morning',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'ဆီချက်ခေါက်ဆွဲ (Si Chat Noodle)',
      imposterHintOrDecoy: 'ပူပူနွေးနွေး / Warm',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'မန်ကျည်းသီးပုစွန်ဟင်း (Tamarind Shrimp Curry)',
      imposterHintOrDecoy: 'ထမင်းဝိုင်း / Dinner',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'ဆာမူဆာ (Samosa)',
      imposterHintOrDecoy: 'ကြွပ်ကြွပ် / Crunchy',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'ဖာလူဒါ (Falooda)',
      imposterHintOrDecoy: 'အေးမြ / Chilly',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'အသုပ်စုံ (Thoke Plate)',
      imposterHintOrDecoy: 'မျှဝေစား / Shared',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'အီကြာကွေး (Youtiao Stick)',
      imposterHintOrDecoy: 'နှစ်စား / Dip',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'ထမင်းပေါင်း (Steamed Rice Bowl)',
      imposterHintOrDecoy: 'အားဖြည့် / Energy',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'နို့အေး (Iced Milk)',
      imposterHintOrDecoy: 'ချိုချို / Sweet',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'ကင်ပွန်းချဉ်ဟင်း (Sour Leaf Soup)',
      imposterHintOrDecoy: 'ချဉ်စပ် / Tangy',
      category: 'Food & Tea Shops',
    ),
    ImposterWordPair(
      word: 'မုန့်ဟင်းခါး (Mohinga)',
      imposterHintOrDecoy: 'ဒေသအစားအစာ / Local Classic',
      category: 'Food & Tea Shops',
    ),
  ],

  'Everyday Objects': [
    ImposterWordPair(
      word: 'ထီး (Umbrella)',
      imposterHintOrDecoy: 'ရာသီဥတု / Weather',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'သော့တွဲ (Keyring)',
      imposterHintOrDecoy: 'အိမ်ပြန် / Returning Home',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'ဖိနပ် (Slippers)',
      imposterHintOrDecoy: 'ခြေထောက် / Foot',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'ရေဗူး (Water Bottle)',
      imposterHintOrDecoy: 'ခရီးထွက် / Outing',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'ကျောပိုးအိတ် (Backpack)',
      imposterHintOrDecoy: 'သယ်ယူ / Carrying',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'မျက်မှန် (Glasses)',
      imposterHintOrDecoy: 'အမြင် / Vision',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'နာရီ (Wristwatch)',
      imposterHintOrDecoy: 'အချိန် / Time',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'ဓာတ်မီး (Flashlight)',
      imposterHintOrDecoy: 'မှောင်မိုက် / Darkness',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'ပိုက်ဆံအိတ် (Wallet)',
      imposterHintOrDecoy: 'ဈေးဝယ် / Spending',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'ယပ်တောင် (Hand Fan)',
      imposterHintOrDecoy: 'အပူ / Heat',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'မှတ်စုစာအုပ် (Notebook)',
      imposterHintOrDecoy: 'မှတ်ဉာဏ် / Memory',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'ဘောပင် (Ballpoint Pen)',
      imposterHintOrDecoy: 'လက်မှတ် / Note',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'တဘက် (Towel)',
      imposterHintOrDecoy: 'ရေချိုးခန်း / Washroom',
      category: 'Everyday Objects',
    ),
    ImposterWordPair(
      word: 'မှန် (Mirror)',
      imposterHintOrDecoy: 'ပြင်ဆင် / Reflection',
      category: 'Everyday Objects',
    ),
  ],

  'Music & Stage': [
    ImposterWordPair(
      word: 'ဂစ်တာ (Acoustic Guitar)',
      imposterHintOrDecoy: 'ညနေစုဝေး / Acoustic Jam',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'ဒရမ်ဆက် (Drum Kit)',
      imposterHintOrDecoy: 'စည်းချက် / Rhythm',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'မိုက်ခရိုဖုန်း (Microphone)',
      imposterHintOrDecoy: 'အသံ / Voice',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'နားကြပ် (Headphones)',
      imposterHintOrDecoy: 'တစ်ကိုယ်တည်း / Solo Mode',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'စင်မြင့် (Stage)',
      imposterHintOrDecoy: 'မီးရောင် / Spotlight',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'သီချင်းစာအုပ် (Chord Book)',
      imposterHintOrDecoy: 'လေ့ကျင့်ခန်း / Practice',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'ပလွေ (Flute)',
      imposterHintOrDecoy: 'လေမှုတ် / Wind',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'ကီးဘုတ် (Keyboard Synth)',
      imposterHintOrDecoy: 'ခလုတ် / Keys',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'ဘေ့စ်ဂစ်တာ (Bass Guitar)',
      imposterHintOrDecoy: 'အောက်ခြေအသံ / Low End',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'အသံသွင်းစတူဒီယို (Recording Studio)',
      imposterHintOrDecoy: 'အခန်း / Booth',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'စပီကာ (Stage Speaker)',
      imposterHintOrDecoy: 'ပရိသတ် / Crowd Sound',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'အမ်ပလီဖိုင်းယား (Guitar Amp)',
      imposterHintOrDecoy: 'ပါဝါ / Gain',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'ပွဲကြည့်စင် (Concert Venue)',
      imposterHintOrDecoy: 'ညဉ့်နက် / Night Show',
      category: 'Music & Stage',
    ),
    ImposterWordPair(
      word: 'သံစဉ် (Melody)',
      imposterHintOrDecoy: 'ခံစားချက် / Mood',
      category: 'Music & Stage',
    ),
  ],

  'Games & Esports': [
    ImposterWordPair(
      word: 'ကစားကွင်း (Board)',
      imposterHintOrDecoy: 'စားပွဲဝိုင်း / Table Session',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'အန်စာတုံး (Dice)',
      imposterHintOrDecoy: 'ကံကြမ္မာ / Chance',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'ဂိမ်းကွန်ထရိုလာ (Gamepad)',
      imposterHintOrDecoy: 'တုံ့ပြန်မှု / Reflex',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'ချန်ပီယံဖလား (Trophy)',
      imposterHintOrDecoy: 'အောင်ပွဲ / Victory',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'ဂိုးကွင်း (Penalty Box)',
      imposterHintOrDecoy: 'ဖိအား / Pressure',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'လိုင်းအပ် (Starting Lineup)',
      imposterHintOrDecoy: 'ဗျူဟာ / Tactics',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'အချိန်ပို (Extra Time)',
      imposterHintOrDecoy: 'ဆိုင်းငံ့ / Overtime',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'စူပါစတားကစားသမား (Captain)',
      imposterHintOrDecoy: 'ခေါင်းဆောင်မှု / Leadership',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'ထောင့်ကန်ဘော (Corner Kick)',
      imposterHintOrDecoy: 'အခွင့်အရေး / Set Piece',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'ပွဲစဉ်ဇယား (Match Fixture)',
      imposterHintOrDecoy: 'အစီအစဉ် / Schedule',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'လိဂ်ပြိုင်ပွဲ (League Table)',
      imposterHintOrDecoy: 'အမှတ်စဉ် / Standings',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'ကွင်းလယ်ဒိုင် (Referee)',
      imposterHintOrDecoy: 'စည်းမျဉ်း / Rules',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'အဖွင့်ဂိုး (Opening Goal)',
      imposterHintOrDecoy: 'အစပျိုး / Kickoff',
      category: 'Games & Esports',
    ),
    ImposterWordPair(
      word: 'အသင်းဖော် (Teammate)',
      imposterHintOrDecoy: 'ပူးပေါင်းမှု / Teamwork',
      category: 'Games & Esports',
    ),
  ],

  'Nature & Travel': [
    ImposterWordPair(
      word: 'အင်းတော်ကြီးအိုင် (Indawgyi Lake)',
      imposterHintOrDecoy: 'ခရီးစဉ် / Journey',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'မီးရထား (Train)',
      imposterHintOrDecoy: 'ခရီးရှည် / Long Haul',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'တောင်တက်လမ်း (Mountain Trail)',
      imposterHintOrDecoy: 'ခြေလျင် / Trek',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'ပတ်စ်ပို့ (Passport)',
      imposterHintOrDecoy: 'နယ်စပ် / Border',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'နေထွက်ချိန် (Sunrise)',
      imposterHintOrDecoy: 'အစောပိုင်း / Dawn',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'ကင်မရာ (Camera)',
      imposterHintOrDecoy: 'အမှတ်တရ / Snapshot',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'တည်းခိုခန်း (Guest House)',
      imposterHintOrDecoy: 'အနားယူ / Rest Stop',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'မြေပုံ (Map)',
      imposterHintOrDecoy: 'လမ်းညွှန် / Direction',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'ကမ်းခြေ (Coastline)',
      imposterHintOrDecoy: 'လှိုင်း / Tide',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'ရေတံခွန် (Waterfall)',
      imposterHintOrDecoy: 'စီးဆင်း / Current',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'စခန်းချ (Camping)',
      imposterHintOrDecoy: 'သဘာဝတော / Outdoors',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'လမ်းခရီး (Road Trip)',
      imposterHintOrDecoy: 'ပြတင်းပေါက် / Window View',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'မိုးရာသီ (Monsoon)',
      imposterHintOrDecoy: 'စိုစွတ် / Rainy',
      category: 'Nature & Travel',
    ),
    ImposterWordPair(
      word: 'ရှုခင်း (Horizon)',
      imposterHintOrDecoy: 'အဝေး / Distance',
      category: 'Nature & Travel',
    ),
  ],

  'Tech & Gadgets': [
    ImposterWordPair(
      word: 'လက်ပ်တော့ (Laptop)',
      imposterHintOrDecoy: 'အလုပ်ခုံ / Desk Work',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'ဝိုင်ဖိုင်ရောက်တာ (Wi-Fi Router)',
      imposterHintOrDecoy: 'ချိတ်ဆက်မှု / Signal',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'ပါဝါဘဏ် (Power Bank)',
      imposterHintOrDecoy: 'ဘက်ထရီ / Battery Life',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'ကီးဘုတ် (Mechanical Keyboard)',
      imposterHintOrDecoy: 'ရိုက်ချက် / Typing',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'မော်နီတာ (Monitor)',
      imposterHintOrDecoy: 'မျက်နှာပြင် / Display',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'ယူအက်စ်ဘီဒရိုက် (USB Flash Drive)',
      imposterHintOrDecoy: 'သိမ်းဆည်း / Storage',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'စမတ်ဖုန်း (Smartphone)',
      imposterHintOrDecoy: 'အိတ်ကပ် / Pocket',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'ဆာဗာ (Home Server)',
      imposterHintOrDecoy: 'ကွန်ရက် / Network Node',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'ဗွီပီအန် (VPN Tunnel)',
      imposterHintOrDecoy: 'လုံခြုံရေး / Privacy',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'အပလီကေးရှင်း (Mobile App)',
      imposterHintOrDecoy: 'စနစ် / Workflow',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'ကုဒ် (Source Code)',
      imposterHintOrDecoy: 'တည်ဆောက်မှု / Build',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'အင်တာနက်လိုင်း (Fiber Line)',
      imposterHintOrDecoy: 'မြန်နှုန်း / Speed',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'ဗီဒီယိုတည်းဖြတ် (Video Editor)',
      imposterHintOrDecoy: 'ဖရိမ် / Timeline',
      category: 'Tech & Gadgets',
    ),
    ImposterWordPair(
      word: 'ယူပီအက်စ် (Mini UPS)',
      imposterHintOrDecoy: 'မီးပြတ်ချိန် / Backup Power',
      category: 'Tech & Gadgets',
    ),
  ],
};

List<ImposterWordPair> wordPairsForCategory(String category) {
  if (category == 'All Zones') {
    return kImposterWordPacks.values.expand((list) => list).toList();
  }
  return kImposterWordPacks[category] ??
      kImposterWordPacks.values.expand((list) => list).toList();
}