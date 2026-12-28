import BihLaw.Defeasible

/-!
# BIH-2199, cross-check (MH-1939)

Закон о предшколском одгоју и образовању (Tuzlanski kanton) čl. 68 st. 2 tač. f and čl. 48 st. 5 against KZ FBiH čl. 121 st. 1,
119 st. 2 and 117 st. 2.

Written from the claim and the articles in `corpus/`, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2199CrossCheck

/-- The groups of offences named in čl. 57a st. 1: 'protiv ustavnog poretka, protiv čovječnosti i međunarodnog prava, protiv
života i tijela, protiv spolne slobode i morala, protiv braka i porodice, protiv zdravlja ljudi, protiv javnog reda i
pravnog prometa, podmićivanja ili protiv službene ili druge odgovorne funkcije'; every other offence is `other`. -/
inductive Offence where
  | constitutionalOrder
  | humanityAndInternationalLaw
  | lifeAndLimb
  | sexualFreedomAndMorals
  | marriageAndFamily
  | health
  | publicOrderAndLegalTransactions
  | bribery
  | officialDuty
  | other
  deriving DecidableEq

/-- The post sought. -/
inductive Post where
  | head
  | educator
  | other
  deriving DecidableEq

/-- The sanction the judgment imposed (KZ čl. 117 st. 2, čl. 125 st. 1). -/
inductive Sentence where
  | released
  | warning
  | fine
  | suspended
  | prison (months : Nat)
  | longTerm
  deriving DecidableEq

/-- A convicted person who seeks a post. `years` counts the full years since the punishment was served, forgiven
or barred by limitation (for a suspended sentence since the end of probation, for a release since finality). -/
structure Case where
  post : Post
  finalConviction : Bool
  /-- The offence is laid down by a law in the Federation (KZ čl. 14 st. 1). -/
  federationOffence : Bool
  offence : Offence
  sentence : Sentence
  punishmentOver : Bool
  years : Nat
  /-- A security measure of the court still limits the right (KZ čl. 121 st. 1). -/
  securityMeasure : Bool
  /-- A new offence, pending proceedings or an unfinished measure stops erasure, or čl. 125 st. 4 excludes it. -/
  erasureStopped : Bool
  /-- The court ordered erasure on request (čl. 125 st. 2). -/
  courtErased : Bool

/-- What is done with the application. -/
inductive Conduct where
  | giveThePost
  | refuse
  deriving DecidableEq

/-- KZ čl. 125 st. 1: the conviction is erased by law after one year (release, suspended sentence), three (fine,
prison up to one year), five (over one to three), ten (over three to five) or fifteen (over five to ten); st. 2: over
ten years only by the court. A judicial warning is not listed; it is never erased here, which no theorem uses. -/
def erased (s : Case) : Prop :=
  s.punishmentOver = true ∧ s.erasureStopped = false ∧
    match s.sentence with
    | .released => 1 ≤ s.years
    | .suspended => 1 ≤ s.years
    | .fine => 3 ≤ s.years
    | .warning => False
    | .prison m =>
        if m ≤ 12 then 3 ≤ s.years else if m ≤ 36 then 5 ≤ s.years
        else if m ≤ 60 then 10 ≤ s.years else if m ≤ 120 then 15 ≤ s.years
        else s.courtErased = true
    | .longTerm => False

def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о предшколском одгоју и образовању"
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25"
    article }

/-- KZ čl. 125 st. 7: 'Brisanjem osude iz kaznene evidencije … počinitelj krivičnog djela smatra se
neosuđivanim.' It takes the person out of every bar that rests on the conviction. -/
def erasure : Exception Case := { source := kz "čl. 125 st. 1, 2, 7", holds := erased }

/-- KZ čl. 121 st. 1, 'osim onih koja su im ograničena sigurnosnom mjerom'. -/
def measure : Exception Case :=
  { source := kz "čl. 121 st. 1", holds := fun s => s.securityMeasure = true }

/-- KZ čl. 121 st. 1, '… ili nastupanjem pravne posljedice osude', with čl. 119 st. 2: consequences 'koje se sastoje u
zabrani sticanja određenih prava traju najduže deset godina od dana izdržane, oproštene ili zastarjele kazne'. For
those ten years a bar laid down by law may stand; afterwards it limits nothing. -/
def consequence : Exception Case :=
  { source := kz "čl. 119 st. 2, čl. 121 st. 1", holds := fun s => s.years < 10 }

/-- KZ čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene
osobe uživaju sva prava … i mogu sticati sva prava', for the offences of čl. 14 st. 1 ('svih krivičnih djela
propisanih zakonima u Federaciji'). The bar at issue is a consequence of čl. 118 st. 2 tač. a (the director) and tač. b (the educator). -/
def rehabilitated : Norm Case Conduct :=
  { source := kz "čl. 121 st. 1, čl. 119 st. 2, čl. 118 st. 2 tač. a, b"
    scope := fun s => s.finalConviction = true ∧ s.federationOffence = true ∧ s.punishmentOver = true ∧
      ((∃ m, s.sentence = .prison m) ∨ s.sentence = .longTerm)
    exceptions := [measure, consequence]
    deontic := .permission fun _ c => c = .giveThePost }

/-- KZ čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana
kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' So the conviction does not keep the
person from the post, unless a security measure does. -/
def noConsequence : Norm Case Conduct :=
  { source := kz "čl. 117 st. 2"
    scope := fun s => s.finalConviction = true ∧ s.federationOffence = true ∧
      (s.sentence = .fine ∨ s.sentence = .warning ∨ s.sentence = .suspended ∨ s.sentence = .released)
    exceptions := [measure]
    deontic := .permission fun _ c => c = .giveThePost }

/-- čl. 68 st. 2 tač. f: 'Za ravnatelja predškolske ustanove ne može biti imenovana osoba: … f) koja je pravomoćno osuđena za neko od kaznenih djela iz članka 57a. stavak (1) ovog zakona'. The offences are those of čl. 57a st. 1; tač. f asks neither for a prison sentence nor
sets an end. -/
def headBar : Norm Case Conduct :=
  { source := cantonal "čl. 68 st. 2 tač. f"
    scope := fun s => s.post = .head ∧ s.finalConviction = true ∧ s.offence ≠ .other
    exceptions := [erasure]
    deontic := .duty fun _ c => c = .refuse }

/-- A person seeking to be director, convicted of an offence against sexual freedom and morals to six years of prison, served eleven years ago: the ten years of čl. 119 st. 2 are over, the fifteen of čl. 125 st. 1 tač. f are not (and the victim is no child, so st. 4 is not met). -/
def witness : Case :=
  { post := .head, finalConviction := true, federationOffence := true, offence := .sexualFreedomAndMorals, sentence := .prison 72
    punishmentOver := true, years := 11, securityMeasure := false, erasureStopped := false, courtErased := false }

/-- The same person fined for the offence, one year after paying the fine (erased only after three). -/
def fined : Case := { witness with sentence := .fine, years := 1 }

/-- **The conflict.** The school law bars the person as director still, while the KZ lets them acquire every right again. Laws of two legal orders and no clause that gives way: nothing settles the pair
(`unsettled_of_order_ne`), and the dates are left out because *posterior* does not reach across them. -/
theorem conflict : GenuineConflict rehabilitated headBar := by
  refine ⟨witness, ⟨?_, ?_, .giveThePost, rfl, by simp [headBar]⟩,
    unsettled_of_order_ne (by simp [rehabilitated, headBar, kz, cantonal]) (fun h => h) (fun h => h)⟩
  · refine ⟨⟨rfl, rfl, rfl, Or.inl ⟨72, rfl⟩⟩, ?_⟩
    intro e he
    simp only [rehabilitated, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [measure, consequence, witness]
  · refine ⟨⟨rfl, rfl, by decide⟩, ?_⟩
    intro e he
    simp only [headBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [erasure, erased, witness]

/-- The second limb of the claim: the bar also follows a fine, from which čl. 117 st. 2 lets no consequence follow. -/
theorem conflict_fine : GenuineConflict noConsequence headBar := by
  refine ⟨fined, ⟨?_, ?_, .giveThePost, rfl, by simp [headBar]⟩,
    unsettled_of_order_ne (by simp [noConsequence, headBar, kz, cantonal]) (fun h => h) (fun h => h)⟩
  · refine ⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩
    intro e he
    simp only [noConsequence, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [measure, fined, witness]
  · refine ⟨⟨rfl, rfl, by decide⟩, ?_⟩
    intro e he
    simp only [headBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [erasure, erased, fined, witness]

/-- Control: for the first ten years after prison the bar may stand and nothing collides. -/
theorem no_collision_within_ten_years (s : Case) (h : s.years < 10) :
    ¬ Collide rehabilitated headBar s :=
  not_collide_of_defeated_left ⟨consequence, by simp [rehabilitated], h⟩

/-- Control: once the conviction is erased the bar is gone. So prison of at most five years never collides after ten
years, unless erasure is stopped. -/
theorem no_collision_once_erased (s : Case) (h : erased s) : ¬ Collide rehabilitated headBar s :=
  not_collide_of_defeated_right ⟨erasure, by simp [headBar], h⟩

/-- Control, the reading not taken: if the bar were a requirement of suitability for the post and no 'zabrana
sticanja prava' of čl. 118 st. 2, čl. 121 st. 1 would leave it alone (written as an exception of the permission) and
nothing would collide. -/
theorem no_collision_if_only_suitability (s : Case) :
    ¬ Collide { rehabilitated with
      exceptions := { source := headBar.source, holds := headBar.scope } :: rehabilitated.exceptions } headBar s :=
  fun h => h.1.2 _ (List.mem_cons_self ..) h.2.1.1

/-- Control, the other reading of tač. f: if the words 'osim ako je nastupila rehabilitacija po posebnom zakonu' of
čl. 57a st. 1 reached it too, and rehabilitation is what KZ čl. 121 (heading 'Rehabilitacija') gives once prison is over, the
bar would end there and nothing would collide with čl. 121. Not taken: tač. f takes over only the offences
('za neko od krivičnih djela iz …'), and tač. a already bars whoever is unfit under that article with its exception,
so on this reading tač. f would add nothing for convictions.
Added after the comparison: that argument alone does not decide, since on the reading taken tač. a is the idle one. The
words do: the twin laws use the same words for a person only charged or investigated (primary schools
čl. 115 st. 11, secondary čl. 136 st. 11), where they can only mean the offences; this law has the same usage for its own
list (čl. 72a st. 11). An inference. -/
theorem no_collision_if_rehabilitation_counts (s : Case) :
    ¬ Collide rehabilitated { headBar with
      exceptions := { source := cantonal "čl. 57a st. 1", holds := rehabilitated.scope } :: headBar.exceptions } s :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) h.1.1

/-- Čl. 48 st. 5 names no body that assesses the unworthiness: the institution that chooses the educator does so first, a court in a dispute. -/
def unworthy : OpenTerm Case :=
  { term := "кривично дјело које га чини недостојним за обављање послова и радних задатака предшколског образовања"
    source := cantonal "čl. 48 st. 5"
    decidedBy := "predškolska ustanova pri izboru odgajatelja, u sporu sud"
    why := "The paragraph names neither the offences nor a body that assesses them." }

/-- Čl. 48 st. 5: 'За одгајатеља не може бити изабрано лице које је правоснажно осуђено за кривично дјело које га чини недостојним за обављање послова и радних задатака предшколског образовања.' It does not repeat the exception for rehabilitation of čl. 57a st. 1, which speaks of everyone who works with children. No end is set. -/
def educatorBar : Norm Case Conduct :=
  { source := cantonal "čl. 48 st. 5"
    scope := fun s => s.post = .educator ∧ s.finalConviction = true ∧ unworthy.Holds s
    exceptions := [erasure]
    deontic := .duty fun _ c => c = .refuse }

/-- Six years of prison, served eleven years ago: the ten years of čl. 119 st. 2 are over, the fifteen of čl. 125 st. 1 tač. f are not. The offence is one that is held to make the person unworthy. -/
def witness_educator : Case :=
  { post := .educator, finalConviction := true, federationOffence := true, offence := .sexualFreedomAndMorals, sentence := .prison 72
    punishmentOver := true, years := 11, securityMeasure := false, erasureStopped := false, courtErased := false }

/-- The same person fined for the offence, one year after paying the fine (erased only after three). -/
def fined_educator : Case := { witness_educator with sentence := .fine, years := 1 }

/-- **The conflict.** If the body holds the offence to make the person unworthy, the school law bars them still, while the KZ lets them acquire every right again. Laws of two legal orders and no clause that gives way: nothing settles the pair
(`unsettled_of_order_ne`), and the dates are left out because *posterior* does not reach across them. -/
theorem conflict_educator (h : Determined [unworthy] witness_educator) : GenuineConflict rehabilitated educatorBar := by
  refine ⟨witness_educator, ⟨?_, ?_, .giveThePost, rfl, by simp [educatorBar]⟩,
    unsettled_of_order_ne (by simp [rehabilitated, educatorBar, kz, cantonal]) (fun h => h) (fun h => h)⟩
  · refine ⟨⟨rfl, rfl, rfl, Or.inl ⟨72, rfl⟩⟩, ?_⟩
    intro e he
    simp only [rehabilitated, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [measure, consequence, witness_educator]
  · refine ⟨⟨rfl, rfl, h unworthy (List.mem_singleton.2 rfl)⟩, ?_⟩
    intro e he
    simp only [educatorBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [erasure, erased, witness_educator]

/-- The second limb of the claim: the bar also follows a fine, from which čl. 117 st. 2 lets no consequence follow. -/
theorem conflict_fine_educator (h : Determined [unworthy] fined_educator) : GenuineConflict noConsequence educatorBar := by
  refine ⟨fined_educator, ⟨?_, ?_, .giveThePost, rfl, by simp [educatorBar]⟩,
    unsettled_of_order_ne (by simp [noConsequence, educatorBar, kz, cantonal]) (fun h => h) (fun h => h)⟩
  · refine ⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩
    intro e he
    simp only [noConsequence, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [measure, fined_educator, witness_educator]
  · refine ⟨⟨rfl, rfl, h unworthy (List.mem_singleton.2 rfl)⟩, ?_⟩
    intro e he
    simp only [educatorBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [erasure, erased, fined_educator, witness_educator]

/-- Control: for the first ten years after prison the bar may stand and nothing collides. -/
theorem no_collision_within_ten_years_educator (s : Case) (h : s.years < 10) :
    ¬ Collide rehabilitated educatorBar s :=
  not_collide_of_defeated_left ⟨consequence, by simp [rehabilitated], h⟩

/-- Control: once the conviction is erased the bar is gone. So prison of at most five years never collides after ten
years, unless erasure is stopped. -/
theorem no_collision_once_erased_educator (s : Case) (h : erased s) : ¬ Collide rehabilitated educatorBar s :=
  not_collide_of_defeated_right ⟨erasure, by simp [educatorBar], h⟩

/-- Control, the reading not taken: if the bar were a requirement of suitability for the post and no 'zabrana
sticanja prava' of čl. 118 st. 2, čl. 121 st. 1 would leave it alone (written as an exception of the permission) and
nothing would collide. -/
theorem no_collision_if_only_suitability_educator (s : Case) :
    ¬ Collide { rehabilitated with
      exceptions := { source := educatorBar.source, holds := educatorBar.scope } :: rehabilitated.exceptions } educatorBar s :=
  fun h => h.1.2 _ (List.mem_cons_self ..) h.2.1.1

/-- Control: if the exception for rehabilitation of čl. 57a st. 1 limited čl. 48 st. 5 too, and meant what KZ čl. 121
gives, nothing would collide with čl. 121. Čl. 48 st. 5 neither repeats it nor refers to čl. 57a: an inference. -/
theorem no_collision_if_rehabilitation_counts_educator (s : Case) :
    ¬ Collide rehabilitated { educatorBar with
      exceptions := { source := cantonal "čl. 57a st. 1", holds := rehabilitated.scope } :: educatorBar.exceptions } s :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) h.1.1

end BihLaw.Findings.Bih2199CrossCheck
