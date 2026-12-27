import BihLaw.Defeasible

/-!
# BIH-3709: contacts of a child with the parent it does not live with: the guardianship authority (Brčko Porodični zakon čl. 128 st. 1) vs the court (čl. 249 st. 2)

Text: Porodični zakon Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 23/07; no amendment found. Formalized in MH-2459.

* čl. 128 st. 1: "Održavanje ličnih odnosa i neposrednih kontakata djeteta s roditeljem s kojim ne živi će urediti Organ starateljstva." St. 2: it respects
  an agreement of the parents in the child's best interest. St. 3 and 4: contacts may be limited or forbidden, and the authority decides when that ends.
* čl. 249 st. 2: "Sporovi iz odnosa roditelja i djece su … sporovi o tome s kojim će roditeljem dijete živjeti, načinu održavanja ličnih odnosa i
  neposrednih kontakata djeteta s drugim roditeljem i o roditeljskom staranju i sporovi o izdržavanju djeteta, bez obzira na to da li se rješava
  samostalno ili zajedno s bračnim sporovima i sporovima o utvrđivanju majčinstva i očinstva."

**Čl. 249 st. 2 gives the dispute to the court**; it does not only name a kind of dispute. It stands in the part on how 'postupaju sudovi kad … odlučuju o
predmetima u odnosima roditelja i djece' (čl. 245 st. 1), and the rules around it take the court's decision on contacts for granted: čl. 248 st. 2 ('Tokom
postupka u kojem odlučuje … o ličnim odnosima i neposrednim kontaktima djeteta s roditeljem s kojim ne živi'), 256 st. 1 ('Kada se u postupku pred sudom
odlučuje …'; the authority is only called to take part), 278 (the court may accept the parents' agreement on contacts), 123 st. 2 ('ukoliko sud
ne odredi drugačije'). The court may not refuse a claim within its competence (law on civil procedure, 28/18, čl. 2 st. 2), and must reject one that
belongs to another authority (čl. 16 st. 2): one body decides, not both.

**Priority.** One act, no clause. Čl. 128 needs no dispute. Čl. 249 st. 2 also covers its other matters and, for contacts alone, the case where the child still
lives with both parents and the contacts are to be settled with the divorce (`unsettled_contacts_only`).

**The doubt.** If čl. 128 is read to cover that case too, by what will follow the divorce, every dispute on contacts is a case of čl. 128. Compared for contacts
alone, the court's rule is then the narrower one and prevails (`settled_if_all_contact_disputes_in_128`): the authority would arrange contacts only where nobody
disputes them. Against that reading: čl. 128 says nothing of it, and its st. 3 and 4 give the authority the limits and bans on contacts, which are
disputed as a rule. The text does not decide it.
-/

namespace BihLaw.Findings.Bih3709

open BihLaw

def pz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Porodični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 23/07", article }

/-- What is to be decided. -/
inductive Predmet where
  /-- personal relations and direct contacts with a parent -/
  | kontakti
  /-- another matter of čl. 249 st. 2 -/
  | drugiIzCl249
  /-- outside čl. 249 st. 2 -/
  | ostalo
  deriving DecidableEq

structure Slucaj where
  predmet : Predmet
  /-- there is a dispute ("spor") brought to be decided -/
  spor : Bool
  /-- the child does not live with the parent concerned -/
  neZiviSRoditeljem : Bool

/-- Conduct: which body decides. -/
inductive Odlucuje where
  | organStarateljstva
  | sud
  deriving DecidableEq

/-- čl. 128 st. 1. Conditions: contacts with a parent; the child does not live with that parent. No dispute is asked for. -/
def cl128 : Norm Slucaj Odlucuje :=
  { source := pz "čl. 128 st. 1"
    scope := fun s => s.predmet = .kontakti ∧ s.neZiviSRoditeljem = true
    deontic := .duty fun _ o => o = .organStarateljstva }

/-- čl. 249 st. 2. Conditions: a dispute on a matter the paragraph lists, alone or with another dispute. -/
def cl249 : Norm Slucaj Odlucuje :=
  { source := pz "čl. 249 st. 2"
    scope := fun s => s.spor = true ∧ s.predmet ≠ .ostalo
    deontic := .duty fun _ o => o = .sud }

/-- A father who lives apart from his son and disputes with the mother when he may see him. -/
def otac : Slucaj := ⟨.kontakti, true, true⟩

theorem collide : Collide cl128 cl249 otac :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Predmet.noConfusion h⟩,
    fun _ h => Odlucuje.noConfusion (h.1.symm.trans h.2)⟩

/-- **BIH-3709.** A father lives apart from his son and wants to see him at weekends; the mother refuses, and he sues for contacts alone. The boy does not live
with him, so by čl. 128 st. 1 the guardianship authority arranges the contacts. It is a dispute on contacts with the other parent, decided 'samostalno',
so by čl. 249 st. 2 the court decides it. One act, conditions that cross, no clause on priority. -/
theorem conflict : GenuineConflict cl128 cl249 :=
  ⟨otac, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.kontakti, false, true⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨.drugiIzCl249, true, true⟩) ⟨rfl, fun h => Predmet.noConfusion h⟩ (fun h => Predmet.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- čl. 249 st. 2 for disputes on contacts alone. -/
def cl249Kontakti : Norm Slucaj Odlucuje :=
  { cl249 with scope := fun s => s.spor = true ∧ s.predmet = .kontakti }

/-- Compared for contacts alone the conditions still cross: in a divorce of parents who live together the court decides on contacts to come. -/
theorem unsettled_contacts_only : ¬ Settled cl128 cl249Kontakti ∧ ¬ Settled cl249Kontakti cl128 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.kontakti, false, true⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := ⟨.kontakti, true, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 128 st. 1 read as covering also the parent with whom the child will not live after the decision. -/
def cl128Wide : Norm Slucaj Odlucuje := { cl128 with scope := fun s => s.predmet = .kontakti }

/-- On that reading, and for contacts alone, the court's rule is the special one and prevails. -/
theorem settled_if_all_contact_disputes_in_128 : Settled cl249Kontakti cl128Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨.kontakti, false, true⟩, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Without a dispute only the guardianship authority acts. -/
theorem no_collision_without_dispute (s : Slucaj) (h : s.spor = false) : ¬ Collide cl128 cl249 s :=
  fun ⟨_, k, _⟩ => Bool.noConfusion (h.symm.trans k.1.1)

end BihLaw.Findings.Bih3709
