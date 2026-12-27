import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3535: an official who refuses people the use of their language because of their nationality: six months to five years (čl. 139 st. 3) vs a fine or up to two years (čl. 140 st. 2)

Krivični zakonik Republike Srpske (64/17 with every amendment to 78/26 applied in `corpus/`; no official consolidated text). Formalized in MH-2465.

The law: 'Ko na osnovu razlike u rasi, boji kože, vjeri, polu, rodu, jeziku, političkom ili drugom ubjeđenju, seksualnom opredjeljenju, nacionalnoj ili etničkoj pripadnosti, …
ili nekom drugom ličnom svojstvu, uskrati ili ograniči slobodu ili pravo čovjeka utvrđeno ustavom, zakonom ili ratifikovanim međunarodnim ugovorom, ili ko na osnovu ove razlike daje građanima
povlastice ili pogodnosti suprotno ustavu, …' (čl. 139 st. 1); persecution of those who stand up for equality (st. 2); 'Ako djelo iz st. 1. i 2. ovog člana učini službeno lice zloupotrebom
službenog položaja ili ovlaštenja, kazniće se kaznom zatvora od šest mjeseci do pet godina.' (st. 3).
'Ko uskrati ili ograniči građanima pravo na upotrebu jezika ili pisma zagarantovanog ustavom, zakonom ili ratifikovanim međunarodnim ugovorom, …' (čl. 140 st. 1); 'Ako djelo iz stava 1. ovog
člana izvrši službeno lice zloupotrebom službenog položaja ili ovlaštenja, kazniće se novčanom kaznom ili kaznom zatvora do dvije godine.' (st. 2).

Modelling choices.
* An official who abuses position or powers stands in both paragraphs, so it is in the situation type.
* A guaranteed right to use a language is a right 'utvrđeno ustavom, zakonom …' (Ustav Republike Srpske čl. 7: the languages of the three peoples and both scripts are official), so its denial is
  one of čl. 139 where the reason is a difference of st. 1.
* **Specialty.** Čl. 140 names no reason: an official who takes no papers in Latin script because only the Cyrillic form is at hand, or out of stubbornness, falls under it alone. Čl. 139 covers
  every other right. So the conditions cross. If every denial of a language or script were made 'na osnovu razlike u … jeziku', čl. 140 would be special and prevail:
  `settled_if_always_discriminatory`. Not taken: st. 1 asks for the reason of the denial, not its object, and does not name script.
* Čl. 140 as the rule for every denial of language, whatever the reason, would remove the conflict too (`not_genuine_if_language_special`). No words say so, and an official would then risk less (two
  years) than anyone who discriminates under čl. 139 st. 1 (three).
* 'Građanima' stands in the plural; the witness has several people, so nothing turns on it.
* One offence described twice: the same official, refusal, people and right, in neighbouring articles of one chapter. The motive is a ground for a graver band, not another harm. That equality is an
  interest of its own is the main objection; were they two offences, nothing would collide: `no_collision_if_two`.
* Conduct: the punishment determined for the act. One band is the permission to choose within it, the other the duty to stay within it, as in BIH-0096 (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* Prison is at least three months (čl. 46 st. 1). Mitigation (čl. 53, 54) lowers floors and never lifts a ceiling: the witness sentence is above one.
* Priority: one act, so posterior orders nothing; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3535

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum of three months (čl. 46 st. 1) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

/-- An official, by abuse of position or powers, treats people in some way. -/
structure Case where
  /-- Denies or limits their guaranteed right to use a language (čl. 140). -/
  deniesLanguage : Bool
  /-- Denies or limits their guaranteed right to use a script (čl. 140). -/
  deniesScript : Bool
  /-- Denies or limits another freedom or right laid down by the constitution, a law or a treaty (čl. 139 st. 1). -/
  deniesOtherRight : Bool
  /-- Gives privileges contrary to the constitution, a law or a treaty (čl. 139 st. 1). -/
  privilege : Bool
  /-- The reason is a difference of nationality, language or another personal quality (čl. 139 st. 1). -/
  difference : Bool
  /-- Persecutes someone for standing up for equality (čl. 139 st. 2). -/
  persecutesAdvocate : Bool

/-- The offence of čl. 140 st. 1. -/
def LanguageDenial (s : Case) : Prop := s.deniesLanguage = true ∨ s.deniesScript = true

/-- Čl. 139 st. 3 with st. 1 and 2, quoted above. The court may impose six months to five years. -/
def equality139 : Norm Case Punishment :=
  { source := kzSource "čl. 139 st. 1, 2, 3"
    scope := fun s => (s.difference = true ∧ (LanguageDenial s ∨ s.deniesOtherRight = true ∨ s.privilege = true)) ∨ s.persecutesAdvocate = true
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 140 st. 2 with st. 1, quoted above. The court must stay within a fine or two years. -/
def language140 : Norm Case Punishment :=
  { source := kzSource "čl. 140 st. 1, 2"
    scope := LanguageDenial
    deontic := .duty fun _ p => fineOrPrisonTo 24 p }

/-- Witness: an official returns the submissions that citizens of one nationality wrote in their own language, because of their nationality. -/
def witness : Case :=
  { deniesLanguage := true, deniesScript := false, deniesOtherRight := false, privilege := false, difference := true, persecutesAdvocate := false }

/-- The official returns papers in one script out of stubbornness, whoever brings them: čl. 140 only. -/
def stubborn : Case := { witness with deniesLanguage := false, deniesScript := true, difference := false }

/-- The official refuses permits because of nationality: čl. 139 only. -/
def otherRight : Case := { witness with deniesLanguage := false, deniesOtherRight := true }

theorem collide : Collide equality139 language140 witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl ⟨rfl, Or.inl (Or.inl rfl)⟩), Norm.applies_of_no_exceptions rfl (Or.inl rfl),
    .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem otherRight_not_language : ¬ LanguageDenial otherRight :=
  fun h => h.elim (fun e => Bool.noConfusion e) (fun e => Bool.noConfusion e)

/-- The witness in words: an official, abusing the position, returns submissions because of the nationality of those who wrote them in their own language. That is a discriminatory denial of a right,
for which čl. 139 st. 3 allows four years, and a denial of the use of a language, for which čl. 140 st. 2 allows at most two. -/
theorem conflict : GenuineConflict equality139 language140 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherRight) (Or.inl ⟨rfl, Or.inr (Or.inl rfl)⟩) otherRight_not_language)
      (not_moreSpecific_of (t := stubborn) (Or.inr rfl)
        (fun h => h.elim (fun g => Bool.noConfusion g.1) (fun e => Bool.noConfusion e)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings that would order the two articles -/

/-- Čl. 140 st. 2, were every denial of a language or script made because of a difference. -/
def language140IfDifference : Norm Case Punishment :=
  { language140 with scope := fun s => LanguageDenial s ∧ s.difference = true }

/-- Not taken: čl. 140 would then be special and prevail. -/
theorem settled_if_always_discriminatory : Settled language140IfDifference equality139 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl ⟨h.2, Or.inl h.1⟩, otherRight, Or.inl ⟨rfl, Or.inr (Or.inl rfl)⟩, fun h => otherRight_not_language h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The denial of a language or script as an exception to čl. 139. -/
def languageException : Exception Case := { source := kzSource "čl. 140", holds := LanguageDenial }

/-- Not taken: nothing would collide. -/
theorem not_genuine_if_language_special :
    ¬ GenuineConflict { equality139 with exceptions := [languageException] } language140 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨languageException, List.mem_cons_self .., h.1.2.1.1⟩) h

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true equality139) (ifTwo false language140) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3535
