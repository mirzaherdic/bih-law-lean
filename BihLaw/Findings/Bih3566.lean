import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3566: an authorised official hands classified data to a foreign state: one to ten years (čl. 163 st. 1) vs at least five years (čl. 164 st. 4 tač. b). Rejected: čl. 163 is special

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15,
40/15, 35/18, 46/21, 31/23, 47/23; 37/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-2450.

The law: 'Ko tajne podatke saopći, preda ili učini dostupnim stranoj državi, stranoj organizaciji ili osobi koja im služi, kaznit će se kaznom zatvora od jedne do deset
godina.' (čl. 163 st. 1, espionage). 'Službeno ili odgovorno lice u institucijama Bosne i Hercegovine ili vojno lice, koje je ovlašteno za određivanje tajnosti podataka ili za pristup
tajnim podacima a koje bez ovlaštenja drugome saopći, preda ili na drugi način učini dostupnim tajni podatak, …' six months to five years (čl. 164 st. 1); 'Kaznom iz stava (1) ovog člana
kaznit će se … ko drugome saopći, preda ili na drugi način učini dostupnim tajni podatak bez dozvole, …' (st. 2). 'Kaznom zatvora od jedne do deset godina kaznit će se ko počini krivično djelo
iz stavova (1) i (2) ovog člana: a) iz koristoljublja; ili b) u pogledu podatka koji je … označen kao "strogo povjerljivo" ili stepenom "tajno" …; ili c) radi saopćavanja, predaje … ili njegove
upotrebe izvan Bosne i Hercegovine.' (st. 3). 'Ako je krivično djelo iz stavova (1) i (3) ovog člana počinilo lice koje, po Zakonu o zaštiti tajnih podataka, ima zakonsko ovlaštenje za određivanje
tajnosti podatka ili za pristup tajnim podacima onog stepena …: a) za krivično djelo iz stava (1) …, kaznom zatvora najmanje tri godine; b) za krivično djelo iz stava (3) …, kaznom zatvora
najmanje pet godina.' (st. 4).

Modelling choices.
* Čl. 164 is not about officials only. Its st. 2 takes anyone who passes a secret datum to another without a permit, with the penalty of st. 1. St. 1 and 2 together cover every unauthorised
  disclosure to anyone; čl. 163 st. 1 covers the disclosure to a foreign state, organisation or its servant. So every case of čl. 163 st. 1 is a case of čl. 164 st. 1 or 2, with one element more.
* St. 3 and 4 are no offences of their own: they grade 'krivično djelo iz stavova (1) i (2)', '(1) i (3)' by motive, grade, place and person. So čl. 164 is one rule whose band depends on these, and
  čl. 163, strictly narrower, displaces it whatever they are. The same reading of the same words as in BIH-2256 and BIH-2261 (FBiH).
* Čl. 163 has gradings of its own: čl. 169 gives at least ten years or long-term prison for espionage that led to a death or endangered lives. It names čl. 163 and not čl. 164.
* What is left for čl. 164 st. 3 tač. c): disclosure abroad to someone who is no foreign state, organisation or servant of one (a newspaper, a private buyer), so no words are emptied (`abroad_private`).
* That an official who spies then has a lower floor than one who tells a newspaper is a matter for the legislator; the clearance weighs within the band of čl. 163 (čl. 48 st. 1).
* Not taken: st. 4 compared alone, as if it did not build on st. 1 and 2. Then the conditions would cross: `conflict_if_st4_alone`.
* Situation: disclosure without authority, deliberate, in peacetime (st. 5 to 7 left out), not the publication excused by st. 9. Čl. 163 does not write 'bez ovlaštenja', but an exchange of data under an agreement
  (Zakon o zaštiti tajnih podataka čl. 29) is no espionage, so the condition stands in the situation, for both articles alike.
* Were they two offences (čl. 53 st. 1), each band would bound its own sentence: `no_collision_if_two`.
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 48 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within
  it, the other the duty to stay within it. As two duties only, overlapping bands would not collide. Prison runs from 30 days to 20 years (čl. 42 st. 1),
  written as 1 to 240 months.
-/

namespace BihLaw.Findings.Bih3566

/-- Conduct: the prison sentence determined for the act, in months. -/
structure Punishment where
  months : Nat
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prison (lo hi : Nat) (p : Punishment) : Prop := lo ≤ p.months ∧ p.months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- An unauthorised, deliberate disclosure of a secret datum to another, in peacetime. -/
structure Case where
  /-- The datum is a secret datum (čl. 1 st. 24) and is told, handed or made available to another. -/
  discloses : Bool
  /-- The other is a foreign state, a foreign organisation or a person who serves them (čl. 163 st. 1). -/
  foreignPower : Bool
  /-- An official or responsible person in the institutions of BiH, or a soldier, authorised to classify or to have access (čl. 164 st. 1); anyone else falls under st. 2. -/
  authorisedOfficial : Bool
  /-- Has the legal authority for data of the very grade disclosed (čl. 164 st. 4). -/
  clearedForGrade : Bool
  /-- For gain, a grade named in st. 3 tač. b), or for disclosure or use outside BiH. -/
  aggravated : Bool
  deriving DecidableEq, Repr

/-- Čl. 163 st. 1, quoted above. The court may impose any sentence of the band. -/
def espionage163 : Norm Case Punishment :=
  { source := kzSource "čl. 163 st. 1"
    scope := fun s => s.discloses = true ∧ s.foreignPower = true
    deontic := .permission fun _ p => prison 12 120 p }

/-- The bands of čl. 164: st. 1 and 2; st. 3; st. 4 tač. a) (for the offence of st. 1 only) and b). -/
def band164 (s : Case) : Punishment → Prop :=
  match s.aggravated, s.clearedForGrade, s.authorisedOfficial with
  | true, true, _ => prison 60 240
  | true, false, _ => prison 12 120
  | false, true, true => prison 36 240
  | false, _, _ => prison 6 60

/-- Čl. 164 st. 1 to 4, quoted above: the official (st. 1) or anyone (st. 2) who discloses to another. The court must stay within the band. -/
def disclosure164 : Norm Case Punishment :=
  { source := kzSource "čl. 164 st. 1 do 4"
    scope := fun s => s.discloses = true
    deontic := .duty fun s p => band164 s p }

/-- Witness: a cleared official of a ministry hands a document marked 'tajno' to a foreign intelligence officer. -/
def witness : Case := { discloses := true, foreignPower := true, authorisedOfficial := true, clearedForGrade := true, aggravated := true }

/-- The same official sells the document to a newspaper abroad: čl. 164 only, still st. 3 tač. c). -/
def newspaper : Case := { witness with foreignPower := false }

/-- A person with no clearance hands a document they came by to a foreign state: čl. 163, and in čl. 164 st. 2 and 3, not st. 4. -/
def outsider : Case := { witness with authorisedOfficial := false, clearedForGrade := false }

/-- The bands do collide for the witness: three years are allowed by čl. 163 st. 1 and below the floor of čl. 164 st. 4 tač. b). -/
theorem collide : Collide espionage163 disclosure164 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ⟨36⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- Every case of čl. 163 st. 1 is a case of čl. 164 st. 1 or 2, and disclosure to others than a foreign power falls under čl. 164 alone: čl. 163 is the special rule and prevails. -/
theorem settled : Settled espionage163 disclosure164 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, newspaper, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two bands are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict espionage163 disclosure164 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Čl. 164 keeps its graver bands, also for disclosure abroad, where the recipient is no foreign power. -/
theorem abroad_private : ¬ espionage163.applies newspaper ∧ disclosure164.applies newspaper ∧ newspaper.aggravated = true :=
  ⟨fun h => Bool.noConfusion h.1.2, Norm.applies_of_no_exceptions rfl rfl, rfl⟩

/-! ## The reading not taken -/

/-- Čl. 164 st. 4 tač. b) as a rule of its own, apart from the offence it grades. -/
def cleared164Alone : Norm Case Punishment :=
  { source := kzSource "čl. 164 st. 4 tač. b"
    scope := fun s => s.discloses = true ∧ s.clearedForGrade = true ∧ s.aggravated = true
    deontic := .duty fun _ p => prison 60 240 p }

/-- Then the conditions would cross (a foreign power and no clearance; a clearance and no foreign power) and nothing would order the bands. -/
theorem conflict_if_st4_alone : GenuineConflict espionage163 cleared164Alone :=
  ⟨witness,
    ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨36⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := outsider) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := newspaper) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne
za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `espionage163`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `espionage163`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := espionage163.source
    scope := espionage163.scope
    deontic := .permission fun _ f => f.first = true ∧ prison 12 120 f.punishment }

/-- `disclosure164`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := disclosure164.source
    scope := disclosure164.scope
    deontic := .duty fun s f => f.first = false → band164 s f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3566
