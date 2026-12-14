import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0049, cross-check (MH-284)

Second formalization, written without reading `BihLaw.Findings.Bih0049` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-radu-u-institucijama-bosne-i-hercegovine/`.

**The law.** Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05,
48/05, 60/10, 32/13, 93/17, 59/22, 88/23; the Parliamentary Assembly's unofficial consolidated text),
čl. 48:

* st. 2: "Plaće se određuju tako što se osnov za obračun plaće množi s koeficijentom, te se ukupan
  iznos uvećava za 0,5% za svaku godinu započetog radnog staža, a najviše 20%."
* st. 3: "Plaće zaposlenika, koji su budžetski korisnici, uređuju se Zakonom o plaćama i naknadama u
  institucijama Bosne i Hercegovine, a plaće ostalih zaposlenika određuju se aktom poslodavca, ako
  zakonom nije drugačije određeno."
* st. 4 tač. a: "Zaposlenici imaju pravo na dodatak na osnovnu plaću za: a) uvećanje na osnovu radnog
  staža, i to kao dodatak od 0,50% na osnovnu plaću za svaku započetu godinu efektivnog staža, a
  najviše do 20% od osnovne plaće;"
* st. 6: "Visinu dodatka na osnovnu plaću iz stava 4. ovoga člana za zaposlenike koji su budžetski
  korisnici uređuju se Zakonom o plaćama i naknadama u institucijama Bosne i Hercegovine, a za ostale
  zaposlenike određuje se aktom poslodavca, ako zakonom nije drugačije određeno."
* čl. 1 st. 2: the law governs employees of the institutions of BiH who are not civil servants (tač.
  a, b) and employees of public enterprises, associations and foundations of BiH, legal persons the
  institutions found and inter-entity corporations, "ako drugim zakonom nije drugačije određeno"
  (tač. c). Čl. 2: zaposlenik, poslodavac.

**The collision.** An employee of a public enterprise of BiH (čl. 1 st. 2 tač. c), not a budget user,
has started his 10th year of radni staž and his 8th year of efektivni staž (two years of his
pensionable service were not spent at work). St. 2 raises his salary for seniority by 10 × 0.5% = 5%;
st. 4 tač. a gives the seniority uplift ("uvećanje na osnovu radnog staža") as an allowance of
8 × 0.50% = 4% of the basic salary. The employer cannot pay one seniority uplift that is both
(`conflict`). Two paragraphs of one article, same conditions, no priority clause: no rule settles it.

**Readings.**

* Both paragraphs fix **one** quantity, the seniority uplift: st. 4 tač. a calls its allowance
  "uvećanje na osnovu radnog staža", the increase st. 2 builds into the salary "za svaku godinu
  započetog radnog staža". If they were two cumulative payments (an uplift inside the salary and an
  allowance on top), there would be no collision, only a doubled uplift up to 40%; nothing in the text
  suggests the law means seniority to count twice.
* St. 2's "ukupan iznos" (osnov × koeficijent) and st. 4's "osnovna plaća" are read as the same base;
  the uplift is modelled in tenths of a percent of it.
* Neither "radni staž" nor "efektivni staž" is defined in the law. They are read as different
  measures (pensionable service against time actually worked), as the different words suggest; where
  the two counts are equal the paragraphs agree and nothing collides. The witness rests on a worker
  whose counts differ.
* For budget users st. 3 and st. 6 hand both the salary and the allowance to the Zakon o plaćama i
  naknadama u institucijama BiH, which is not in `corpus/`: an exception to both norms alike. For the
  other employees the employer's act decides "ako zakonom nije drugačije određeno"; st. 2 and st. 4
  tač. a are such law (they fix the percentage), so they govern. Under the other reading of st. 6 (the
  employer's act sets the height of every st. 4 allowance) st. 4 tač. a's percentage would not bind
  non-budget employees and the collision would disappear for them; it is not taken, as st. 4 tač. a
  then would bind nobody.
* "ako drugim zakonom nije drugačije određeno" (čl. 1 st. 2 tač. c) and st. 3/6's "ako zakonom nije
  drugačije određeno" are one exception to both norms.
-/

namespace BihLaw.Findings.Bih0049CrossCheck

open BihLaw

/-- An employee whose salary is computed. -/
structure Employee where
  /-- a zaposlenik of an employer listed in čl. 1 st. 2 (čl. 2 tač. a, b) -/
  covered : Bool
  /-- a budget user ("budžetski korisnik", čl. 48 st. 3, st. 6) -/
  budgetUser : Bool
  /-- another law provides otherwise (čl. 1 st. 2 tač. c, čl. 48 st. 3, st. 6) -/
  otherLawOtherwise : Bool
  /-- started years of radni staž -/
  radniStaz : Nat
  /-- started years of efektivni staž -/
  efektivniStaz : Nat
  deriving Repr, DecidableEq

/-- The seniority uplift paid, in tenths of a percent of the basic salary (5 = 0.5%). -/
abbrev Uplift := Nat

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23",
    article }

/-- čl. 48 st. 3 and st. 6: budget users' salaries and allowances are regulated by the Zakon o
plaćama i naknadama u institucijama BiH. -/
def budgetUsers : Exception Employee :=
  { source := src "čl. 48 st. 3, st. 6", holds := fun e => e.budgetUser = true }

/-- čl. 1 st. 2 tač. c, čl. 48 st. 3 and st. 6: "ako (drugim) zakonom nije drugačije određeno". -/
def otherLaw : Exception Employee :=
  { source := src "čl. 1 st. 2 tač. c; čl. 48 st. 3, st. 6",
    holds := fun e => e.otherLawOtherwise = true }

/-- The uplift st. 2 fixes: 0.5% per started year of radni staž, at most 20%. -/
def upliftRadni (e : Employee) : Uplift := min (5 * e.radniStaz) 200

/-- The uplift st. 4 tač. a fixes: 0.50% per started year of efektivni staž, at most 20%. -/
def upliftEfektivni (e : Employee) : Uplift := min (5 * e.efektivniStaz) 200

/-- čl. 48 st. 2. Conditions: an employee under the law (čl. 1 st. 2), not a budget user, no other
law providing otherwise. Duty: the salary "uvećava za 0,5% za svaku godinu započetog radnog staža, a
najviše 20%". -/
def radniUplift : Norm Employee Uplift :=
  { source := src "čl. 48 st. 2",
    scope := fun e => e.covered = true,
    exceptions := [budgetUsers, otherLaw],
    deontic := .duty fun e u => u = upliftRadni e }

/-- čl. 48 st. 4 tač. a. Same conditions. Duty (the employee's right): "uvećanje na osnovu radnog
staža … dodatak od 0,50% na osnovnu plaću za svaku započetu godinu efektivnog staža, a najviše do 20%
od osnovne plaće". -/
def efektivniUplift : Norm Employee Uplift :=
  { source := src "čl. 48 st. 4 tač. a",
    scope := fun e => e.covered = true,
    exceptions := [budgetUsers, otherLaw],
    deontic := .duty fun e u => u = upliftEfektivni e }

/-- The witness: an employee of a public enterprise of BiH, not a budget user, in his 10th year of
radni staž and his 8th of efektivni staž. -/
def witness : Employee :=
  { covered := true, budgetUser := false, otherLawOtherwise := false, radniStaz := 10,
    efektivniStaz := 8 }

theorem collide : Collide radniUplift efektivniUplift witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro e he
    simp [radniUplift] at he
    rcases he with he | he <;> subst he <;> simp [budgetUsers, otherLaw, witness]
  · intro e he
    simp [efektivniUplift] at he
    rcases he with he | he <;> subst he <;> simp [budgetUsers, otherLaw, witness]
  · intro u ⟨h1, h2⟩
    have h1' : u = 50 := h1
    have h2' : u = 40 := h2
    exact absurd (h1'.symm.trans h2' : (50 : Nat) = 40) (by decide)

/-- Two paragraphs of one article with the same conditions and no clause on priority. -/
theorem unsettled :
    ¬ Settled radniUplift efektivniUplift ∧ ¬ Settled efektivniUplift radniUplift :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An employee of a public enterprise of BiH, not a budget user, with 10 started years of radni
staž and 8 of efektivni staž: st. 2 requires a seniority uplift of 5%, st. 4 tač. a one of 4% of the
same basic salary. No single uplift meets both. -/
theorem conflict : GenuineConflict radniUplift efektivniUplift :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0049CrossCheck
