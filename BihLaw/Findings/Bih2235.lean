import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2235: official who refuses someone the use of their language because of their nationality: a fine or up to one year (čl. 177 st. 3) vs one to eight years (čl. 177 st. 2)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1618.

The law: 'Ko na osnovu razlike u rasi, boji kože, narodnosnoj ili etničkoj pripadnosti, vjeri, političkom ili drugom uvjerenju, spolu, spolnoj sklonosti, jeziku, obrazovanju,
društvenom položaju ili socijalnom porijeklu, uskrati ili ograniči građanska prava utvrđena međunarodnim ugovorom, Ustavom, zakonom, drugim propisom ili općim aktom u Federaciji, ili
ko na osnovu takve razlike ili pripadnosti ili kojeg drugog položaja daje pojedincima neopravdane povlastice ili pogodnosti …' (čl. 177 st. 1). 'Službena ili odgovorna osoba u
Federaciji koja učini krivično djelo iz stava 1.ovog člana, kaznit će se kaznom zatvora od jedne do osam godina.' (st. 2). 'Službena ili odgovorna osoba u institucijama u Federaciji
koja suprotno propisima o ravnopravnoj upotrebi jezika i pisama konstitutivnih naroda i ostalih koji žive na teritoriji Bosne i Hercegovine uskrati ili ograniči građaninu da pri
ostvarivanju svojih prava ili pri obraćanju organima vlasti i institucijama u Federaciji, trgovačkim društvima i drugim pravnim osobama upotrijebi svoj jezik ili pismo, kaznit će se
novčanom kaznom ili kaznom zatvora do jedne godine.' (st. 3).

Modelling choices.
* The use of one's language before the authorities, laid down by the rules on the equal use of languages and scripts, is a civil right 'utvrđen … Ustavom, zakonom, drugim propisom', so its
  denial on a ground of st. 1 is an offence of st. 1. A denial of st. 3 is thus a denial of a right (`deniesRight`); st. 1 and 2 also cover every other right.
* Does st. 3 need a ground of st. 1? It names none: an official who takes no Cyrillic submissions because they cannot read them, or because the form is printed in one script, falls under it.
  So the conditions cross: st. 3 has the denial without discrimination, st. 2 the discriminatory denial of another right.
* Not taken: that every denial of a language is made 'na osnovu razlike u … jeziku'. Then st. 3 would lie wholly inside st. 2, be special and prevail (`settled_if_always_discriminatory`).
  St. 1 asks for the reason of the denial, a difference between persons, not for its object.
* Not taken either: that st. 3 takes all denials of language out of st. 2, whatever the reason. The act does not say it, and the discriminatory denial would then cost an official less (up
  to one year) than it costs anyone else under st. 1 (six months to five years).
* One offence described twice: the same official, the same refusal, the same right of the same citizen, in one article. The motive of st. 1 is a ground for a graver range, not another
  victim or good. Were they two (čl. 54), nothing would collide: `no_collision_if_two`.
* 'Do jedne godine' starts at 30 days (čl. 43 st. 1), written as one month.
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog
  djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih2235

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- An official or responsible person in an institution in the Federation intentionally treats a citizen in some way. -/
structure Case where
  /-- They deny or limit the use of the citizen's own language or script in exercising rights or addressing authorities, institutions, companies or other legal persons, contrary to
  the rules on the equal use of languages and scripts (st. 3). -/
  deniesLanguage : Bool
  /-- They deny or limit another civil right laid down by a treaty, the Constitution, a law, another regulation or a general act (st. 1). -/
  deniesOtherRight : Bool
  /-- They give someone unjustified privileges (st. 1, second alternative). -/
  privilege : Bool
  /-- The reason is a difference of race, nationality, religion, language or another ground of st. 1 (for a privilege also 'kojeg drugog položaja'). -/
  discriminatory : Bool

/-- A civil right is denied: the use of one's language, or another. -/
def deniesRight (s : Case) : Prop := s.deniesLanguage = true ∨ s.deniesOtherRight = true

/-- čl. 177 st. 2 with st. 1, quoted above. Conditions encoded: an official or responsible person who, on a ground of st. 1, denies a right or gives a privilege. The court may impose any
sentence of the range; a fine is not provided. -/
def discrimination : Norm Case Punishment :=
  { source := kzSource "čl. 177 st. 1, st. 2"
    scope := fun s => s.discriminatory = true ∧ (deniesRight s ∨ s.privilege = true)
    deontic := .permission fun _ c => match c with
      | .fine => False
      | .prison m => 12 ≤ m ∧ m ≤ 96 }

/-- čl. 177 st. 3, quoted above. Condition encoded: an official or responsible person who denies the use of a language or script, for whatever reason. The court must stay within the range. -/
def languageDenial : Norm Case Punishment :=
  { source := kzSource "čl. 177 st. 3"
    scope := fun s => s.deniesLanguage = true
    deontic := .duty fun _ c => match c with
      | .fine => True
      | .prison m => 1 ≤ m ∧ m ≤ 12 }

/-- Witness: an official returns a citizen's submission written in the citizen's own language, because of the citizen's nationality. -/
def witness : Case := { deniesLanguage := true, deniesOtherRight := false, privilege := false, discriminatory := true }

/-- The official returns it because they cannot read the script: st. 3 only. -/
def cannotRead : Case := { witness with discriminatory := false }

/-- The official refuses the citizen a permit because of their nationality: st. 2 only. -/
def otherRight : Case := { witness with deniesLanguage := false, deniesOtherRight := true }

/-- The witness in words: an official returns a submission because of the nationality of the citizen who wrote it in their own language. That is a discriminatory denial of a right, for which
st. 2 lets the court impose three years, and a denial of the use of a language, for which st. 3 forbids more than one. -/
theorem conflict : GenuineConflict discrimination languageDenial :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (Or.inl rfl)⟩,
      Norm.applies_of_no_exceptions rfl rfl,
      .prison 36, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherRight) ⟨rfl, Or.inl (Or.inr rfl)⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := cannotRead) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading that every denial of a language is discriminatory -/

/-- st. 3, were every denial of a language one 'na osnovu razlike u … jeziku'. -/
def languageDenialIfDiscriminatory : Norm Case Punishment :=
  { languageDenial with scope := fun s => s.deniesLanguage = true ∧ s.discriminatory = true }

/-- Not taken: st. 3 would then be special to st. 2 and prevail. -/
theorem settled_if_always_discriminatory : Settled languageDenialIfDiscriminatory discrimination :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2, Or.inl (Or.inl h.1)⟩, otherRight, ⟨rfl, Or.inl (Or.inr rfl)⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true discrimination) (ifTwo false languageDenial) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2235
