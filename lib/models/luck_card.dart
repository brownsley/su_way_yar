enum LuckActionType {
  payEachPlayer,
  collectFromEachPlayer,
  payBank,
  receiveFromBank,
}

class LuckCard {
  final String id;
  final String titleMy;
  final String descriptionMy;
  final LuckActionType actionType;
  final int amount;

  const LuckCard({
    required this.id,
    required this.titleMy,
    required this.descriptionMy,
    required this.actionType,
    required this.amount,
  });
}

const List<LuckCard> defaultLuckCards = [
  LuckCard(
    id: 'luck_club_cash_found',
    titleMy: 'ကလပ်မှာ ပိုက်ဆံကောက်ရ',
    descriptionMy: 'မူးပြီး ခြေထောက်နဲ့ နင်းထားတဲ့ ပိုက်ဆံကို ဘယ်သူမှ မမြင်အောင် ကောက်သိမ်းလိုက်ပြီ +1,200 Ks',
    actionType: LuckActionType.receiveFromBank,
    amount: 1200,
  ),
  LuckCard(
    id: 'luck_gf_treat_back',
    titleMy: 'ရည်းစားက အမ်း',
    descriptionMy: 'ရည်းစားက အမ်းလိုက်ပြန်ပြီ +1,000 Ks',
    actionType: LuckActionType.receiveFromBank,
    amount: 1000,
  ),
  LuckCard(
    id: 'luck_friend_flex_back',
    titleMy: 'ရေပိုက်ပြင်',
    descriptionMy: 'အပျိုကြီး အိမ်ရေပိုက်သွားပြင်ပြီး ပိုက်ဆံရ +800 Ks',
    actionType: LuckActionType.receiveFromBank,
    amount: 800,
  ),
  LuckCard(
    id: 'luck_club_hype_collect',
    titleMy: 'ကံထူး',
    descriptionMy: 'ဘစ်အစုတ်လေးတွေ ရောင်းတာ တစ်ယောက်ဆီက +400 Ks ရတယ်',
    actionType: LuckActionType.collectFromEachPlayer,
    amount: 400,
  ),

  LuckCard(
    id: 'luck_ktv_mic_broken',
    titleMy: 'KTV မိုက်ပြဿနာ',
    descriptionMy: 'KTV မှာ မိုက်ကို ဓားလို ဝှေ့ရမ်းရင်း ပျက်သွားလို့ လျော်ကြေး -900 Ks ပေးလိုက်ရတယ်',
    actionType: LuckActionType.payBank,
    amount: 900,
  ),
  LuckCard(
    id: 'luck_treat_gf_back',
    titleMy: 'ရည်းစားကို အမ်းရ',
    descriptionMy: 'စိတ်ကောက်ပြေအောင် မုန့်လိုက်ကျွေးပြီး အမ်းပေးလိုက်ရတယ် -1,000 Ks',
    actionType: LuckActionType.payBank,
    amount: 1000,
  ),
  LuckCard(
    id: 'luck_moto_flat_tire',
    titleMy: 'ဆိုင်ကယ်ဘီးပေါက်',
    descriptionMy: 'အရေးကြီးချိန်မှ ဘီးက ပေါက်ရတယ်လို့ ဖာခါးနဲ့ -650 Ks ကုန်ပြီ',
    actionType: LuckActionType.payBank,
    amount: 650,
  ),
  LuckCard(
    id: 'luck_motor_pick_caught',
    titleMy: 'မော်တော်ပီကယ် မိ',
    descriptionMy: 'ပီကယ်မြင်တာနဲ့ လန့်ပြီး ရှောင်လိုက်တာ ပိုမိသွားပြီ -1,500 Ks',
    actionType: LuckActionType.payBank,
    amount: 1500,
  ),
  LuckCard(
    id: 'luck_red_light_run',
    titleMy: 'မီးနီဖြတ်',
    descriptionMy: 'မီးနီဖြတ်ချလိုက်တာ -1,100 Ks ထွက်သွားပြီ',
    actionType: LuckActionType.payBank,
    amount: 1100,
  ),
  LuckCard(
    id: 'luck_donation_ambush',
    titleMy: 'အလှူခံ ဝိုင်းဝန်းခံရ',
    descriptionMy: 'အလှူခံအဖွဲ့နဲ့ တည့်တည့်တိုးပြီး မရှောင်နိုင်တော့လို့ -700 Ks ထည့်လိုက်ရတယ်',
    actionType: LuckActionType.payBank,
    amount: 700,
  ),
];