import BihLaw.Defeasible

/-!
# BIH-3923, cross-check (MH-2613)

Second formalization, written from the articles alone: Zakon o preduzećima Brčko distrikta Bosne i Hercegovine
(49/11, 11/20), čl. 17 st. 3, against Zakon o registraciji poslovnih subjekata u Brčko distriktu Bosne i Hercegovine
(11/20), čl. 71 st. 2 and 3.
-/

namespace BihLaw.Findings.Bih3923CrossCheck

/-- What the entry records. -/
inductive Entry where
  | companyName
  | otherData
  deriving DecidableEq

/-- A person's case against a **final** entry in the Brčko Register, as that person claims it (whether the claim is
right is for the court, čl. 73 st. 3, under both laws). Finality belongs to the type, so to both norms: čl. 71 st. 2
speaks of a 'konačni upis', čl. 17 st. 3 of the name of a registered company, published, and only a 'pravosnažno
rješenje' is published (čl. 85 st. 1 of the registration law). Days are numbered from any fixed day. -/
structure Case where
  entry : Entry
  /-- the claimant is a registered company -/
  claimantRegistered : Bool
  /-- the attacked entry is of a company registered later than the claimant -/
  laterThanClaimant : Bool
  /-- the attacked name is not clearly distinct from the claimant's -/
  notClearlyDistinct : Bool
  /-- a legal interest on any other footing -/
  otherInterest : Bool
  /-- čl. 72 tač. a or b, or an entry inadmissible by law for a reason other than the name -/
  otherGround : Bool
  /-- the day the claimant learnt of the entry -/
  learnt : Nat
  /-- the day of publication in the Službeni glasnik -/
  gazetteDay : Nat
  /-- the day of publication on the court's board and the Register's web page -/
  boardDay : Nat

/-- Čl. 17 st. 3's own case: a registered company against the confusable name of a company registered later. -/
def NameDispute (s : Case) : Prop :=
  s.entry = .companyName ∧ s.claimantRegistered = true ∧ s.laterThanClaimant = true ∧ s.notClearlyDistinct = true

/-- 'neosnovani upis': čl. 72 of the registration law, 'c) u drugim slučajevima u kojima je po zakonu, upis bio
nedopustiv …'. A name not clearly distinct from a registered one is inadmissible by law: 'Naziv preduzeća mora se
jasno razlikovati od naziva drugih preduzeća, koja su registrovana u Distriktu' and 'Sud će odbiti prijavu' (čl. 17
st. 1 and 2 of the company law); for the same or similar activity also 'Pod istom ili sličnom firmom ne mogu biti
upisana dva ili više poslovnih subjekata' (čl. 51 st. 1 of the registration law). -/
def Unfounded (s : Case) : Prop := s.otherGround = true ∨ NameDispute s

/-- 'Osoba koja ima pravni interes': the company whose name is confused has it, others may. -/
def LegalInterest (s : Case) : Prop := s.otherInterest = true ∨ NameDispute s

/-- Čl. 17 st. 3: 'Ako registrovano preduzeće smatra da se naziv drugog preduzeća ne razlikuje jasno od njegovog
naziva, može podnijeti zahtjev za brisanje naziva kasnijeg registrovanog preduzeća iz Registra, … u roku od tri (3)
mjeseca od saznanja spornog naziva, a najkasnije u roku od tri (3) godine od objavljivanja spornog naziva u
Službenom glasniku.' The conduct is the day of filing. Three months are taken at their shortest (89 days), three
years at 1095, which only narrows the permission. `enacted`: the consolidated text 49/11 (29 November 2011) already
holds it, so this is the latest day it can date from (the law itself is 11/01). -/
def companyLaw : Norm Case Nat :=
  { source := { jurisdiction := .brcko, rank := .law,
                act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
                gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article := "čl. 17 st. 3" }
    enacted := 20111129
    scope := NameDispute
    deontic := .permission fun s day => s.learnt ≤ day ∧ day ≤ s.learnt + 89 ∧ day ≤ s.gazetteDay + 1095 }

/-- Čl. 71 st. 2 and 3: 'Osoba koja ima pravni interes može nadležnom registarskom sudu podnijeti zahtjev za brisanje
neosnovanog konačnog upisa.' 'Zahtjev iz stava 2 ovog člana može se podnijeti u roku od 15 dana od dana saznanja za
upis, a najkasnije u roku od 90 dana od dana objavljivanja na oglasnoj tabli suda i internetskoj stranici Registra.'
'Brisanje' includes 'prestanak važenja pojedinačnog podatka upisanog u Glavnoj knjizi Registra' (čl. 2 tač. o), so
the deletion of a name too. An entry counts as published one day after the publication (čl. 85 st. 2): one day is
added. A later request is out of time. `enacted`: the law was adopted on 11 March 2020 and entered into force on the
eighth day after publication (čl. 90), so not before this day; it applies from 1. 1. 2021. -/
def registrationLaw : Norm Case Nat :=
  { source := { jurisdiction := .brcko, rank := .law,
                act := "Zakon o registraciji poslovnih subjekata u Brčko distriktu Bosne i Hercegovine",
                gazette := "Službeni glasnik Brčko distrikta BiH 11/20", article := "čl. 71 st. 3" }
    enacted := 20200319
    scope := fun s => LegalInterest s ∧ Unfounded s
    deontic := .duty fun s day => day ≤ s.learnt + 15 ∧ day ≤ s.boardDay + 1 + 90 }

/-- The name case is one of the cases of an unfounded entry, not the only one: čl. 17 st. 3 is the special rule. -/
theorem special : PrevailsBy .specialis companyLaw registrationLaw := by
  refine ⟨rfl, rfl, fun t ht => ⟨Or.inr ht, Or.inr ht⟩, ?_⟩
  refine ⟨⟨.otherData, false, false, false, true, true, 0, 0, 0⟩, ⟨Or.inl rfl, Or.inl rfl⟩, ?_⟩
  intro h
  exact Entry.noConfusion h.1

/-- The registration law is the later act. -/
theorem later : PrevailsBy .posterior registrationLaw companyLaw :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- A registered company learns on day 10 of the confusable name of a company registered later, published on day 5
both in the gazette and on the court's board, and files on day 60. Čl. 17 st. 3 allows it (within three months and
three years); under čl. 71 st. 3 the time ended on day 25. The earlier rule is special, the later one general,
and neither law says which prevails. -/
theorem conflict : GenuineConflict companyLaw registrationLaw := by
  refine ⟨⟨.companyName, true, true, true, false, false, 10, 5, 5⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl, rfl, rfl⟩, Or.inr ⟨rfl, rfl, rfl, rfl⟩⟩, 60, ?_, ?_⟩,
    unsettled_specialis_posterior special later⟩
  · exact ⟨by decide, by decide, by decide⟩
  · intro h
    exact absurd h.1 (by decide)

end BihLaw.Findings.Bih3923CrossCheck
