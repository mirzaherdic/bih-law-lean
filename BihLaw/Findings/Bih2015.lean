import BihLaw.Defeasible

/-!
# BIH-2015: organisation that lost its licence for safety at work and meets all conditions again: no new application for 12 months (FBiH rulebook 23/21 čl. 21 st. 3) vs the licence for whoever meets the conditions (Zakon o zaštiti na radu čl. 64 st. 1)

Formalized in MH-1443. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020 (čl. 93). "Rulebook": Pravilnik o uvjetima
koje moraju ispunjavati ovlaštene organizacije …, 23/21, issued under ZZNR čl. 65 st. 4 and 66 st. 3, published 24. 3. 2021, in force the next day (čl. 26).

* ZZNR čl. 64 st. 1: 'Privrednom društvu ili ustanovi koja ispunjava kadrovske, organizacijske, tehničke i druge uvjete …, federalni ministar izdaje dozvolu …'
* ZZNR čl. 64 st. 4 lists when the licence is withdrawn and attaches nothing to the withdrawal for the time after it; čl. 65 (the procedure) does not either.
* ZZNR čl. 66 st. 3: the minister prescribes 'organizacijske, kadrovske, tehničke i druge uvjete koje moraju ispunjavati ovlaštene organizacije …, postupak i način
  utvrđivanja tih uvjeta'.
* Rulebook čl. 21 st. 3: 'Organizacija kojoj je dozvola … oduzeta iz razloga navedenih u stavu (1) tač. b) do e) ovog člana, ne može podnijeti novi zahtjev za
  izdavanje dozvole u roku od 12 mjeseci od dana donošenja rješenja iz stava (2) ovog člana.'

**The readings.**
* *'Izdaje dozvolu'.* The minister issues the licence to a company or institution that meets the conditions; no discretion is given. So such an applicant may ask for
  and obtain it.
* *Is the ban one of the 'drugi uvjeti' of čl. 64 st. 1 and 66 st. 3?* Read as no. The delegation covers conditions an organisation meets and the procedure of
  establishing them. The rulebook itself does not write the ban as a condition: its conditions stand in Parts Three to Five and are proved with the application
  (čl. 18 st. 2), while the ban stands in the article on withdrawal, shuts out the application itself however the conditions stand, and spares the organisation
  withdrawn for not meeting the conditions (tač. a). It is a consequence of the breach, which the law does not provide; a ministry's bylaw stays 'u granicama
  ovlaštenja' (Zakon o organizaciji organa uprave u Federaciji BiH, 35/05, čl. 67 st. 1).
-/

namespace BihLaw.Findings.Bih2015

open BihLaw

/-- The grounds of withdrawal, rulebook čl. 21 st. 1. -/
inductive Ground where
  /-- tač. a: no longer meets the conditions -/
  | a
  /-- tač. b: issued on untrue data -/
  | b
  /-- tač. c: tasks not done lawfully, found in the Ministry's supervision -/
  | c
  /-- tač. d: the same, on the labour inspection's proposal -/
  | d
  /-- tač. e: the duties of čl. 19 st. 3 and 4 not met -/
  | e
  deriving DecidableEq, Repr

/-- An organisation that wants a licence. -/
structure Applicant where
  /-- a company or an institution (ZZNR čl. 64 st. 1) -/
  companyOrInstitution : Bool
  /-- it meets every staff, organisational, technical and other condition of rulebook čl. 5 to 17 and can prove it (čl. 18 st. 2) -/
  meetsConditions : Bool
  /-- the ground on which an earlier licence of it was withdrawn, if any -/
  withdrawnFor : Option Ground
  /-- full months since the decision on the withdrawal was made -/
  monthsSince : Nat
  deriving Repr

inductive Conduct where
  /-- it files a new application and obtains the licence on it -/
  | applyAndObtain
  /-- it files no application -/
  | noApplication
  deriving DecidableEq, Repr

/-- ZZNR čl. 64 st. 1 (quoted above). Conditions: a company or institution; it meets the conditions. Allowed: it applies and obtains the licence. -/
def lawLicence : Norm Applicant Conduct :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article := "čl. 64 st. 1" }
    enacted := 20201107
    scope := fun x => x.companyOrInstitution = true ∧ x.meetsConditions = true
    deontic := .permission fun _ c => c = .applyAndObtain }

/-- Rulebook čl. 21 st. 3 (quoted above). Conditions: a licence withdrawn on one of the grounds b to e; fewer than 12 months since the decision. Compliant: no new
application. -/
def rulebookBan : Norm Applicant Conduct :=
  { source := { jurisdiction := .fbih, rank := .bylaw,
                act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
                gazette := "Službene novine Federacije BiH 23/21", article := "čl. 21 st. 3" }
    enacted := 20210325
    scope := fun x => (∃ g, x.withdrawnFor = some g ∧ g ≠ .a) ∧ x.monthsSince < 12
    deontic := .duty fun _ c => c = .noApplication }

def witness : Applicant := { companyOrInstitution := true, meetsConditions := true, withdrawnFor := some .e, monthsSince := 3 }

/-- The witness in words: a company sent its yearly documentation late and lost the licence (tač. e). Three months later it applies with proof of its staff, equipment
and premises, all as prescribed. The law gives the licence to a company that meets the conditions; the rulebook forbids the application for nine months more. -/
theorem conflict : GenuineConflict lawLicence rulebookBan :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨.e, rfl, Ground.noConfusion⟩, by decide⟩,
      .applyAndObtain, rfl, Conduct.noConfusion⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after 12 months nothing collides. -/
theorem apart_after_twelve_months (x : Applicant) (h : 12 ≤ x.monthsSince) : ¬ Collide lawLicence rulebookBan x :=
  fun ⟨_, hb, _⟩ => Nat.not_lt_of_le h hb.1.2

/-- Control: an organisation that lost the licence for no longer meeting the conditions (tač. a) is not barred. -/
theorem apart_for_ground_a (x : Applicant) (h : x.withdrawnFor = some .a) : ¬ Collide lawLicence rulebookBan x := by
  intro ⟨_, hb, _⟩
  obtain ⟨g, hg, hne⟩ := hb.1.1
  exact hne (Option.some.inj (hg.symm.trans h))

end BihLaw.Findings.Bih2015
