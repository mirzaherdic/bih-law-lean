# Method: what counts as a conflict: two fine ranges for one act

Part of `docs/method/conflicts.md`, which names the other parts; moved here word for word from `docs/method/conflicts--fines-and-penalties.md`, which has the misdemeanour laws in general (among them VAT and excise fines, which an item below calls "above").

## Two fine ranges for one act

FBiH Zakon o prekršajima čl. 24: where one act is several misdemeanours ("više prekršaja"), a fine is fixed for each and a single one imposed
from them. Ask first how many misdemeanours there are (čl. 2 st. 1: each is the breach of a regulation). Decided in MH-831 and MH-1161:

- **Laws of two bodies (canton and Federation)**: two. Each body may fine only breaches of its own regulations (čl. 12 st. 3), also where its
  own duty is worded by reference to the other's law. Each range bounds its own fine: no collision, reject with `not_genuine` (BIH-0887, BIH-0709).
- **A law of BiH and a law of an entity** (MH-2018, MH-2015, BIH-2874 to 2877, rejected): two, as above. The state law covers only misdemeanours of state acts (čl. 1, 4), FBiH čl. 12 st. 3 counts the bodies of BiH among those
  that fine only breaches of their own regulations, and both laws have the rule on several misdemeanours (state čl. 21). An inference: prove one misdemeanour as a control, and Protocol No. 7 čl. 4 (no second
  punishment) as an exception: then one range is applied alone. For an RS or Brčko act read that order's own misdemeanour law first.
- **Two points of one act that punish the breach of the same rule by the same act of the same offender**: one misdemeanour, described twice.
  Čl. 24 has nothing to join and both ranges bound the one fine: a finding if specialis does not order them (BIH-0096, BIH-0274). Add the
  control that nothing collides if they are two (`no_collision_if_two`).
- **One prohibition stated in two articles** (MH-1247): where both forbid the same act of the same person on the same thing, it is one rule stated twice.
  An article that only classes conduct (traffic law čl. 42a, 'smatra se') is no rule of its own; the rule is the one breached.
- **Which conditions to compare for specialis** (MH-1247): alternatives that are different facts (alcohol 'ili' drugs) are compared one by one, on both
  sides (BIH-1679 settled); a list that names one thing with its parts, or a class, is compared whole. Prove what the other division gives.
- **Noise against music in the cantonal public order laws** (MH-2849). Ask which item is the class of all noise ('ili na drugi način') and compare that one whole:
  - the heavier item is the class and the lighter one names noise 'iz vozila': the lighter one is special and prevails (Kanton 10 čl. 8 st. 2 and 3, BIH-2967, rejected).
  - the heavier item is on music 'bez odobrenja' (BIH-2899, 2962, certified): only its limb on too loud recorded music is narrower than the item on noise. Take a live performance over loudspeakers, and prove the limbs one by one.
  - the lighter item is the class and the other is on songs beside banners and graffiti (BIH-2896, proved twice): the words may mean songs that disturb by their content. Prove both; the finding stays a `candidate`, also after a cross-check.
- **Rockets fired without approval, under the item on pyrotechnic articles 'bez odobrenja' and the item on firing 'rakete ili sličan eksplozivan materijal' against the rules** (ŽP; MH-2849, MH-3541, BIH-2897, certified): one misdemeanour, and the
  conditions cross (a fountain; a forbidden hour). An inference: prove as controls two misdemeanours, rockets as no pyrotechnic articles, and the firing of rockets cut out of the first item (it then prevails).
- **Two penal items that cite one article of the same law** (ŽZH weapons law; MH-2039). Compare what each cites:
  - the same article in the same words: the conditions are equal (BIH-2887, proved once).
  - one item names a paragraph, the other the whole article ('postupi protivno odredbama članka 75.'): the article is a class, compared whole, and the item on the paragraph prevails (BIH-2888, rejected). An inference: prove the paragraph alone as a control.
  - one item joins that article to another one, or to other persons (BIH-2889, proved once): compared one by one the conditions are equal, compared whole the other item prevails. Without words that decide, prove both; the finding stays a `candidate`, also after a cross-check.
  - one item also uses a word the act defines more narrowly ('poribljavanje' is planned stocking; FBiH freshwater fishing law čl. 52, 53; MH-1990, BIH-2771, proved once): the definition and the division each change the result. Prove all four
    combinations; the finding stays a `candidate`, also after a cross-check.
- **'Streljačka organizacija ne izda ispravu' beside 'streljačka organizacija ili lovačko udruženje ne izda potvrdu … do strelišta'** (RS weapons law čl. 73, 74; MH-3549, BIH-4067, proved once): whole, they cross. Prove the one offender alone (the lighter item prevails) and 'do strelišta' as a mere description as controls; the finding stays a `candidate`, also after a cross-check.
- **A threat with a gun, under the items on threats and on use of a weapon** (SBK; MH-3659, BIH-2972, certified): one misdemeanour; they cross, as a gun can threaten property. Prove the limb on persons alone as a control.
- **Two points that punish breaches of different rules**, though by one act: two misdemeanours, no collision.
  So a missing cabinet, a condition of the approval, and a weapon left within reach (MH-2045, BIH-2923, rejected): each can be broken alone. An inference: prove one misdemeanour as a control.
- **'I odgovorno lice u pravnom licu i obrtnik' after a paragraph that already fines the craftsman** (MH-2045, BIH-2920, 2921, proved once): the craftsman is one natural person under both ranges, and the persons cross.
  Prove as controls the responsible person *at* a craftsman, two fines side by side, and only the second paragraph divided by person.
- **Carrying 'bez odobrenja' beside carrying 'bez oružnog lista'** (MH-2045, BIH-2922, rejected): where the first item cites the article on the approval to acquire, it is the narrower rule. Read which document each item means in the law's own list;
  an inference, so prove the letters alone as a control.
- **Two items of the FBiH hunting law on one hunt** (MH-1989, BIH-2765, 2766, proved once). 'Ne osigura odobrenje' beside 'postupi protivno odredbama člana 56.': the first may speak to the user who issues the paper, the second to who hunts; prove the
  two addressees and the item that reaches both as controls. 'Nedozvoljenim sredstvima, na nepropisan način i izvan određenog vremena' beside the closed season: whole, they cross; one by one it turns on whether the 'time' is also the hour. No words
  decide; the findings stay `candidate`s, also after a cross-check.
- **Two laws of one body**: čl. 12 st. 3 does not separate them. Apply the same-rule test; if they are one, specialis and posterior come next.
- **Two points of one weapons law on one omission** (MH-1987, BIH-2784 to 2786, proved once). All are inferences: say so, and prove the other reading as a control. A point an amendment added beside an older one it does not mention: no *posterior* inside one act.
  'Ne zamijeni ispravu' beside 'ne podnese zahtjev za zamjenu': the same omission where the police replace the document on request and the act uses both for one thing. 'Ne izda potvrdu i o izdanoj potvrdi ne obavijesti': joined as printed, the
  second half holds whenever the first does, so the point has the cases of one that names the missing certificate alone; prove it with 'ili' too, which settles the pair. Look for 'ili' in the other points of the article.
- **A weapons law whose older item cites one article and whose newer item covers 'odredbe članka 6.'** (ŽP; MH-2038, BIH-2882, 2883, proved once): one prohibition stated twice, and only the ban in point is compared. 'Bez odobrenja' is not 'bez odgovarajuće isprave':
  a list with parts and ammunition, compared whole, crosses. Prove the weapon, or the one act, taken alone as a control: it settles the pair. 'Osim onog navedenog u članku 53' goes with the words before it; prove the wider exception too.
- **St. 1 names 'pravna osoba ili obrtnik' in some items, st. 2 fines 'obrtnik' less 'za prekršaje iz stavka (1)'** (ŽP čl. 63; MH-2038, BIH-2884, proved once): the same case, item by item. Unlike BIH-2970 (below), st. 2 is not empty without that case: it keeps the items that
  name only a legal person. Prove the three ways out (all items compared, legal persons counted in, a second fine). No words decide; the finding stays a `candidate`, also after a cross-check.
- **A weapon at a gathering, gathering law and later weapons law of one canton** (MH-2368): one rule stated twice. Compare the rules that fine (who is fined), not the bans they refer to. 'Oružje' is a class, compared whole:
  where the weapons law bans only some kinds at gatherings ('vatrenog, vazdušnog i hladnog'), a gas pistol falls under the gathering law alone, the conditions cross and the later weapons law prevails (BIH-3353 to 3355, rejected).
  Where it bans every weapon, the gathering law is strictly narrower and earlier, and the finding stays (BIH-3351, 3352, certified). Prove the other division as a control. An earlier law's 'samo ovim zakonom mogu se propisati …' speaks to
  lawmakers and is no clause of priority: an inference, so prove the other reading too.
- **The parent of a child under 14: a cantonal fine for the neglect against ZP čl. 40 st. 7** ('kao da ga je sam učinio'; MH-2033, MH-2682, MH-2683, MH-2736, MH-2761, MH-2767, BIH-2797, 2798, 2891, 2892, 2908, 2909, certified): read as one misdemeanour. The person, omission and consequence are the same, and
  st. 7 has no fine of its own but sends to the canton's fine for the child's offence, so čl. 12 st. 3 does not make two. An inference: prove two misdemeanours as a control, and 'maloljetnik' kept to 14 to 18 (čl. 40 st. 8) as another. Where the ranges overlap, no two duties
  collide: write one range as a permission and the other as a duty (BIH-2798).
- **Noise from the balcony of a flat, where the definition counts the balcony as a public place** (ŽZH, HNK, Kanton 10, USK, TK; MH-2850, MH-3548, BIH-2900, 2963, 2964, 2968, 2969, proved twice; BIH-4056 to 4058, proved once): one misdemeanour, and compared whole the two items cross. Whether the item on flats is the
  special rule for noise there, or the definition's sentence on flats is compared alone (then it is often the narrower, unless the item on flats asks for a level of sound or an hour), no words decide. Prove both; the finding stays a `candidate`, also after a cross-check.
  Where that sentence covers every offence of the law (USK čl. 3 st. 2, TK čl. 4), it also reaches insolent behaviour: the conditions still cross, and only shouting taken apart as well settles the pair. Prove that too.
- **An order that closes a place in an epidemic, under the item on orders barring a place and the later item on epidemic orders** (ZDK, TK; MH-2848, MH-3533, BIH-2799, 2800, certified): one order, one act, so one misdemeanour. 'Mjere za zaštitu … od zaraznih bolesti' is a class,
  compared whole, and the conditions cross. Prove the closures taken apart (the later item prevails) and two misdemeanours as controls.
  Against a graver form of the first item (in a group or masked, Kanton 10 čl. 33 st. 5; MH-3548, BIH-4059, proved once) the conditions cross also with the closures apart. Prove as a further control the epidemic item taking such orders out of the first one.
- **A drunk person's quarrel, under the item on quarrels and the item on drinking that leads to a disturbance** (TK, BPK; MH-2848, MH-3533, BIH-2801, 2913, proved twice): the harm is the same, but the acts named differ (the quarrel, the drinking), and ZP čl. 2 st. 2 ties a misdemeanour to the act. No words
  decide whether they are one or two. Prove both; the finding stays a `candidate`, also after a cross-check.
- **A fight with brass knuckles, under the item on fights and the item on 'naročito drsko ponašanje', whose definition names it** (ŽP, ŽZH, BPK, HNK, Kanton 10; MH-2847, MH-3658, BIH-2894, 2895, 2912, 2961, 2966, proved twice): one misdemeanour, since the definition
  has the means used 'u vršenju prekršaja'. Its limb on means of special danger is a class and crosses with fights. If every public fight is insolent, the item on fights is the narrower; if the example 'bokser u tuči' is taken alone, the item on insolence is. No words
  decide. Prove all three; the finding stays a `candidate`, also after a cross-check. ŽP's definition of a fight 'uz pomoć pogodnih predmeta' and the higher range for insolence in Kanton 10 are signs, no clause.
- **A fine on 'imalac' beside one on 'pravno lice' in the state animal welfare law** (čl. 41, 42; MH-2011, BIH-2845, proved once): the definition puts legal persons under both. Whether čl. 41 still means individuals, no words decide: prove both; the finding stays a
  `candidate`, also after a cross-check.
- **Two duties to report beside one change** (FBiH environmental law čl. 141, 142; MH-1973): a notice of the change planned, for the permit, and one of the state changed, for the danger of an accident, are two rules, each broken alone (BIH-2734, rejected). Two
  notices that both follow the same fact, to the same body (the closing of a plant, BIH-4596, proved once), are read as one. Inferences: prove the other number of misdemeanours as a control.
- Čl. 19 lets a fine go below the minimum in mitigating circumstances: use a witness without them, or one above a ceiling.
- **Fines of state acts** (state Zakon o prekršajima, 41/07 to 65/20; MH-1466): the same tests. Čl. 21 has the rule of čl. 24 and binds the courts of both
  entities and Brčko (čl. 8 st. 2). All state fines come from laws of BiH or decisions of the Council of Ministers (čl. 4), so two state laws are 'two laws of
  one body'. The law has no rule on mitigation: čl. 8 st. 2 leaves that to the entity or Brčko law of the court, so choose the witness as under čl. 19 above.
- **The indirect tax procedure law** (89/05; MH-2200, MH-2230): čl. 109 st. 2 has a fine imposed for each of several misdemeanours, also by one act; čl. 103 st. 3 (the gravest rule only) is read as the case of one misdemeanour
  that several rules describe. An inference: only so do both keep a use. No conflict between them, nor of čl. 103 st. 3 with čl. 21 of the state law (BIH-3237, 3206, rejected).
- **Two ranges in the state law on customs misdemeanours** (28/22; MH-2417, BIH-3405 to 3410): čl. 103 st. 3 above does not bind the courts there. 'Odgovorna lica' are those who commit what is laid down 'u ovom
  zakonu' (čl. 106 st. 1), čl. 108 st. 3 leaves customs misdemeanours to a special law, and 28/22 čl. 43 has the courts apply the material provisions 'ovog zakona' (so also Zakon o prekršajima čl. 8 st. 1). The 'carinska pitanja'
  of čl. 103 st. 1 are then the customs breaches the procedure law fines itself. An inference: say so and prove the other reading as a control
  (`BihLaw/Findings/Bih3405.lean`, not to be opened in the cross-checks of BIH-3405 to 3410). For an act that the procedure law fines
  too, see the next item; VAT and excise fines, which no special law takes out, are above.
- **A customs breach that the procedure law fines too** (MH-2419, BIH-3415 to 3418, rejected): čl. 108 st. 3 gives it to 28/22, so čl. 116 to 121 give way where that law fines the act, and čl. 2 st. 2 does not take back what
  the same law gives away. An inference (čl. 116 and 119 name customs papers): prove the other reading as a control. Čl. 103 st. 3 then has one rule only. Read čl. 6 first: 'indirektni porezi' covers import and export duties
  only where they are named, so čl. 117 and 121 do not reach them. Not decided: VAT or excise lost through the same customs declaration.
- **The same rule, in that law**: look at the article of the customs law each point cites. The same article and the same carrying or filing: one misdemeanour. Different articles: a doubt (BIH-3406), stated in `explanation`.
  Where one point is narrower than several others taken together, prove that comparison as a control: the text does not say whether they are one rule (BIH-3406, 3410).
  Applied in MH-2418: the same article for a warehouse keeper's removal of goods (BIH-3411); different ones, so a doubt that keeps the finding a `candidate` also after a cross-check, in BIH-3412 to 3414.
  'Ne ispunjava obaveze' is a class, compared whole; prove the duties one by one as a control.
- The FBiH law covers misdemeanours of federal, cantonal and municipal regulations tried in the Federation. For fines of an RS or Brčko act
  read that order's own misdemeanour law; until it is in `corpus/`, the doubt stays in `explanation`.
- **Notices put up against municipal rules, under the item on any notice 'na javnom mjestu' and the item on 'javno istaknute' notices of authorities and companies ('te objave i oglase')** (ŽZH, HNK; MH-2851, BIH-2898, 2965, certified): a display the public can see
  need not be in a place it may enter; read the law's definition of 'javno mjesto' for parts of houses in view. So the conditions cross. An inference: prove as controls every display as one in a public place (the heavier item prevails), and the item on
  advertisements alone for any issuer (the lighter one does).
- **A parent who urges a minor to an offence, under the item on parents and the item on whoever urges to that offence** (ŽZH begging, Kanton 10 fights; MH-2851, BIH-2901, 2971, certified): one misdemeanour, and 'prekršaji propisani ovim zakonom' is a class, compared
  whole, so the conditions cross. Prove the offences one by one and two misdemeanours as controls. Look first whether the urging is a crime (KZ čl. 219 st. 2: a child forced to beg, or led 'iz koristoljublja') and whether a graver paragraph 'prema djetetu' takes the case ('dijete' was under 14 in KZ čl. 2 until 58/25).
- **'Za prekršaj iz stavka (1) kaznit će se … osoba koja obavlja … obrt' with a higher range** (Kanton 10 čl. 11; MH-2851, BIH-2970, rejected): the rule for the craftsman is the special one, where st. 1 keeps other persons (a licensed 'srodna djelatnost'). Were st. 1 to bind
  the craftsman too, st. 2 could never be applied to one. An inference: prove both paragraphs side by side as a control.
- **An insurer that denies the ministry insight, under a special pension law and the later general one** (MH-3082, BIH-2980, proved once): one misdemeanour where the general law puts the ministry over the whole work of the insurer. The special law's clause
  that the general one is subsidiary and the later date point opposite ways. Prove two misdemeanours, the clause not binding the later law, and the clause deciding alone; the finding stays a `candidate`, also after a cross-check.
- **The FBiH nature law's fines (čl. 232, amounts of 10/25) against the older hunting and fishing laws** (MH-2008, BIH-2839 to 2841, 2843, rejected): one rule, but the conditions cross, so the later nature law prevails. Čl. 232 fines less than čl. 119 bans ('**zaštićenih**
  životinja', means that 'mogu prouzročiti …', an `OpenTerm`), while the older laws fine for all game and all fish; 'nova vrsta' may be a native one; 'suprotno odredbama člana 26' also covers a breach of the plans. An inference: prove the class divided (or the
  list of čl. 119 alone) as a control, where the older law is special and the conflict genuine.
- **One point of a ban that joins two descriptions with 'odnosno', and a penal item for each** (air law čl. 49 tač. c, 74, 76; MH-1974, BIH-2736, proved once): read as one ban, the items cross. Prove two bans, and each item divided alone (the pair is then settled, in either
  direction), as controls. No words decide; the finding stays a `candidate`, also after a cross-check.
