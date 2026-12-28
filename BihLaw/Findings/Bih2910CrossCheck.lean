import BihLaw.Defeasible

/-!
# Bih2910, second formalization (MH-2761)

A caterer in Kanton Sarajevo who is punished again within two years for a public order offence of the list: the
cantonal law has the ban on catering imposed 'obavezno'; FBiH Zakon o prekršajima čl. 32 st. 3 and 4 lets the
court impose it, on a natural person only on finding a danger of new offences. Written without opening the first
module.
-/

namespace BihLaw.Findings.Bih2910CrossCheck

open BihLaw

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o prekršajima protiv javnog reda i mira"
    gazette := "Službene novine Kantona Sarajevo 18/07, 7/08, 34/20"
    article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25"
    article := article }

/-- FBiH čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će
se ovaj zakon." It names the norm to apply; across two legal orders it does not settle the pair. -/
def otherLawInFederation (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- Whom čl. 10 st. 2 names. -/
inductive Offender where
  /-- 'preduzeće ili drugo pravno lice' -/
  | company
  /-- 'imalac radnje' -/
  | owner
  /-- 'odgovorno lice' of the company -/
  | responsiblePerson
  /-- 'lice kome je povjereno vođenje radnje' -/
  | entrusted
  deriving DecidableEq

/-- The offences, by the items čl. 10 st. 3 lists. -/
inductive Offence where
  /-- čl. 8 st. 3 tač. h -/
  | gambling
  /-- čl. 8 st. 4 tač. a -/
  | alcoholToMinorOrDrunk
  /-- čl. 8 st. 4 tač. c -/
  | noise
  /-- čl. 8 st. 5 tač. d -/
  | disobeyedOrder
  /-- čl. 8 st. 5 tač. i -/
  | drugsInPublic
  /-- čl. 9 st. 4: duty to keep order on the business premises and report breaches -/
  | orderOnPremises
  /-- any offence outside the list of st. 3 -/
  | unlisted
  deriving DecidableEq

structure Case where
  offender : Offender
  /-- 'koja se bavi ugostiteljskom djelatnošću' -/
  catering : Bool
  offence : Offence
  /-- The offence was committed in carrying on that activity (FBiH čl. 32 st. 3). -/
  inActivity : Bool
  /-- At least 18: čl. 40 st. 1 does not list čl. 32 among the articles applied to minors (added after the comparison
  with the first module). No part for a company. -/
  adult : Bool
  /-- A penalty for the offence is being imposed ('prilikom izricanja kazni'). -/
  penaltyImposed : Bool
  /-- An earlier final punishment: its offence and the months since. -/
  earlier : Option (Offence × Nat)
  /-- What the court found under čl. 32 st. 3: that leaving the activity open could lead to new offences. It is the
  court's finding on the record, not the danger itself; the theorems hold for both answers where they do not name one. -/
  courtFoundDanger : Bool
  /-- What the court found under čl. 32 st. 4: that the ban is fitting to prevent new offences. -/
  courtFoundFitting : Bool

/-- What the court does with the ban: none, or a ban of so many days. -/
abbrev Ban := Option Nat

/-- A month, taken as 30 days; no proof turns on it. -/
def months (n : Nat) : Nat := 30 * n

/-- 'u toku posljednje dvije godine bilo kažnjeno pravosnažnom odlukom za neki od prekršaja' of the list. -/
def Case.repeated (s : Case) : Prop := ∃ o m, s.earlier = some (o, m) ∧ o ≠ .unlisted ∧ m ≤ 24

/-- KS čl. 10 st. 3: "Ako se prilikom izricanja kazni za prekršaje iz čl. 8. stav (3) tačka h), stav (4) tač. a) i c),
stav (5) tačka d) i i) i člana 9. stav (4) ovog zakona utvrdi da je lice iz stava (2) ovog člana u toku posljednje
dvije godine bilo kažnjeno pravosnažnom odlukom za neki od prekršaja predviđen u navedenim članovima, tom licu će se
obavezno izreći zaštitna mjera iz stava (2) ovog člana." The measure of st. 2 is the ban on catering 'u periodu do šest mjeseci'. St. 5 ('mogu se izreći i ako
kazna … nije izrečena') is about cases without a penalty, which st. 3 does not cover. -/
def mandatory : Norm Case Ban :=
  { source := cantonSource "čl. 10 st. 3"
    scope := fun s => s.catering = true ∧ s.offence ≠ .unlisted ∧ s.penaltyImposed = true ∧ s.repeated
    deontic := .duty fun _ c => ∃ d, c = some d ∧ 0 < d ∧ d ≤ months 6 }

/-- What the federal law lets the court do. No ban is always open ('Sud može'). A ban on a company: when it proves
fitting, up to six months (st. 4). On a natural person: when the court finds the danger, three months to a year
(st. 3). -/
def federalAllows (s : Case) : Ban → Prop
  | none => True
  | some d =>
    if s.offender = .company then s.courtFoundFitting = true ∧ 0 < d ∧ d ≤ months 6
    else s.courtFoundDanger = true ∧ months 3 ≤ d ∧ d ≤ months 12

/-- The persons and offences of čl. 32 st. 3 and 4. The responsible person of a company is left out: for them st. 1
and 2 have a rule of their own, which gives way 'ako propisom kojim se određuje prekršaj nije drugačije određeno'. -/
def federalScope (s : Case) : Prop :=
  s.offender ≠ .responsiblePerson ∧ (s.offender = .company ∨ (s.inActivity = true ∧ s.adult = true))

/-- FBiH čl. 32 st. 3: "Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je
počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i
dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti." St. 4: "Sud
može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest mjeseci koja se ukažu
odgovarajućim u sprečavanju budućeg činjenja prekršaja." Čl. 12 st. 2: "Organi ovlašteni za donošenje propisa o
prekršajima mogu propisivati samo kazne i zaštitne mjere predviđene ovim zakonom i u granicama koje određuje ovaj
zakon." Čl. 29 says the same of every measure ('Sud može …', for the shortest time needed). -/
def discretion : Norm Case Ban :=
  { source := fbihSource "čl. 32 st. 3–4"
    scope := federalScope
    overrides := otherLawInFederation
    deontic := .permission federalAllows }

/-- The same paragraphs as a limit on the court: it may do nothing outside them. -/
def limit : Norm Case Ban := { discretion with deontic := .duty federalAllows }

/-- A caterer did not take the measures for order on the premises (čl. 9 st. 4) and is being fined; a year ago they were
finally fined for the same. -/
def caterer (o : Offender) (danger fitting : Bool) : Case :=
  { offender := o, catering := true, offence := .orderOnPremises, inActivity := true, adult := true
    penaltyImposed := true
    earlier := some (.orderOnPremises, 12), courtFoundDanger := danger, courtFoundFitting := fitting }

theorem mandatory_applies (o : Offender) (d f : Bool) : mandatory.applies (caterer o d f) := by
  refine Norm.applies_of_no_exceptions rfl ⟨rfl, ?_, rfl, .orderOnPremises, 12, rfl, ?_, by decide⟩ <;>
    simp [caterer]

theorem discretion_applies {o : Offender} (ho : o ≠ .responsiblePerson) (d f : Bool) :
    discretion.applies (caterer o d f) :=
  Norm.applies_of_no_exceptions rfl ⟨ho, Or.inr ⟨rfl, rfl⟩⟩

/-- Leaving the ban out is open to the court under the federal law and forbidden by the cantonal one: for the
company, the owner and the person entrusted with the business, and whatever the court found. -/
theorem collide {o : Offender} (ho : o ≠ .responsiblePerson) (d f : Bool) :
    Collide discretion mandatory (caterer o d f) :=
  ⟨discretion_applies ho d f, mandatory_applies o d f, none, trivial, fun ⟨_, h, _⟩ => by cases h⟩

theorem unsettled : ¬ Settled discretion mandatory ∧ ¬ Settled mandatory discretion :=
  unsettled_of_order_ne (by simp [discretion, mandatory, cantonSource, fbihSource]) (fun h => h) (fun h => h)

/-- The owner of a café, no danger found: the court may leave the ban out, and the canton orders it. -/
theorem conflict : GenuineConflict discretion mandatory :=
  ⟨caterer .owner false false, collide (by decide) false false, unsettled⟩

/-- The same for a company, also where the ban would be fitting. -/
theorem conflict_company : GenuineConflict discretion mandatory :=
  ⟨caterer .company false true, collide (by decide) false true, unsettled⟩

/-- For a natural person without a finding of danger the clash is sharper: the federal law forbids the very ban the
canton orders. It does not depend on reading 'može' as a freedom to leave the ban out. -/
theorem conflict_limit : GenuineConflict limit mandatory := by
  refine ⟨caterer .owner false false, ⟨discretion_applies (by decide) false false,
    mandatory_applies _ _ _, ?_⟩, unsettled_of_order_ne
      (by simp [limit, discretion, mandatory, cantonSource, fbihSource]) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, d, hd, _⟩
  subst hd
  simp [limit, federalAllows, caterer] at h₁

/-- Čl. 113 st. 2 reaches the cantonal law. -/
theorem clause_reaches_canton : discretion.overrides mandatory.source := by
  refine ⟨rfl, Or.inr ⟨_, rfl⟩, ?_⟩
  simp [mandatory, cantonSource]

/-! ## Controls -/

/-- The other reading of 'može': only a power with limits, which a law may turn into a duty. Then a company for which
the ban is fitting can be banned under both laws, and so can an owner in whom the court found the danger. -/
theorem no_clash_if_only_a_limit :
    ¬ Deontic.Clash limit.deontic mandatory.deontic (caterer .company false true) ∧
      ¬ Deontic.Clash limit.deontic mandatory.deontic (caterer .owner true false) := by
  constructor <;> intro h <;> refine h (some 120) ⟨?_, 120, rfl, by decide, by decide⟩ <;>
    simp [federalAllows, caterer, months]

/-- Without an earlier punishment st. 3 does not apply and nothing collides (st. 2 has 'može'). -/
theorem no_collision_first_time (s : Case) (h : s.earlier = none) : ¬ Collide discretion mandatory s := by
  intro hc
  obtain ⟨_, _, h', _⟩ := hc.2.1.1.2.2.2
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih2910CrossCheck
