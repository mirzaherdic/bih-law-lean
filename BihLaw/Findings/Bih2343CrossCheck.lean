import BihLaw.Defeasible

/-!
# BIH-2343, cross-check (MH-2167)

Second formalization, written from the claim and the articles in `corpus/` only.

A mother in a maternity ward has no document. The rulebook has the cantonal ministry of the interior establish her identity by taking her
fingerprint 'ili na drugi način' (čl. 5 st. 3). The state law forbids biometric data for identification (čl. 11 st. 1) and
allows them only if a law prescribes it or in listed cases (čl. 57a).

The result turns on the cantonal laws on police officers. Each gives the police the power to establish the identity of a person without a
document by the methods of forensic technique; those of Kanton Sarajevo (čl. 13 st. 1) and of the Bosansko-podrinjski kanton (čl. 14
st. 1) name 'daktiloskopiranje'. If that power reaches the mother, a law prescribes the processing.

* `conflict`: on the narrow reading (the power serves only the prevention of offences and public order) the norms collide.
* `no_conflict_if_police_law_reaches`: on the wide reading (any person without a document) they never do.
-/

namespace BihLaw.Findings.Bih2343CrossCheck

structure Situation where
  bornInHealthInstitution : Bool
  /-- The mother has an identity card, a passport or another document with her personal number and photograph (čl. 5 st. 2). -/
  hasDocument : Bool
  /-- Her identity can be established in a way that needs no biometric data. -/
  otherWay : Bool
  explicitConsent : Bool
  /-- She is physically or legally unable to give consent. -/
  unableToConsent : Bool
  /-- A law other than the cantonal law on police officers prescribes the fingerprint. -/
  otherLaw : Bool
  /-- Processing by a competent authority to prevent or prosecute crime (state čl. 5 st. 3). -/
  crimePrevention : Bool
  begunBefore : Bool
  date : Nat

structure Conduct where
  fingerprintTaken : Bool

/-- Rulebook čl. 5 st. 3: 'Ako majka djeteta nema bilo koju ispravu iz stava 2. ovog člana, u tom slučaju zdravstvena ustanova treba zatražiti da
kantonalno ministarstvo unutrašnjih poslova … utvrdi identitet majke putem uzimanja otiska prsta majke ili na drugi način.' The ministry may
choose the fingerprint; the text asks neither for consent nor that other ways fail. St. 2 concerns Form 1, births in a health institution. -/
def fingerprintAllowed : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih
        rank := .bylaw
        act := "Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti"
        gazette := "Službene novine Federacije BiH 68/12, 83/14"
        article := "čl. 5 st. 3" }
    scope := fun s => s.bornInHealthInstitution = true ∧ s.hasDocument = false
    deontic := .permission fun _ _ => True }

def protectionLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article := article }

/-- State čl. 11 st. 1: 'obrada … biometrijskih podataka u svrhu jedinstvene identifikacije lica … je zabranjena'; 'daktiloskopski podaci' are biometric
(čl. 4 tač. r). Čl. 57a st. 1: 'samo ako je propisana zakonom ili ako je nužna za zaštitu lica, imovine, klasificiranih podataka, poslovnih
tajni ili za pojedinačnu i sigurnu identifikaciju korisnika usluga', the last with explicit consent (st. 2).

Exceptions, read widely: explicit consent; a law; vital interests of a person unable to consent (čl. 11 st. 2 tač. c) and the necessity
of čl. 57a, each only where no other way exists, since what another way achieves is not 'nužno'; čl. 5 st. 3; čl. 116 st. 2. The rulebook
is no 'zakon'. `policeLawReaches`: the power of the cantonal laws on police officers covers a mother without a document. -/
def biometricsOnlyByLaw (policeLawReaches : Prop) : Norm Situation Conduct :=
  { source := protectionLaw "čl. 11 st. 1, čl. 57a st. 1"
    scope := fun s => 20251005 ≤ s.date
    exceptions :=
      [ { source := protectionLaw "čl. 11 st. 2 tač. a, čl. 57a st. 2", holds := fun s => s.explicitConsent = true },
        { source := protectionLaw "čl. 11 st. 2 tač. c", holds := fun s => s.unableToConsent = true ∧ s.otherWay = false },
        { source := protectionLaw "čl. 57a st. 1 (nužna)", holds := fun s => s.otherWay = false },
        { source := protectionLaw "čl. 11 st. 2 tač. g, čl. 57a st. 1 (propisana zakonom)"
          holds := fun s => s.otherLaw = true ∨ (policeLawReaches ∧ s.hasDocument = false) },
        { source := protectionLaw "čl. 5 st. 3", holds := fun s => s.crimePrevention = true },
        { source := protectionLaw "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 } ]
    deontic := .duty fun _ c => c.fingerprintTaken = false }

/-- A mother able to decide, who refuses; her husband could identify her. -/
def witness : Situation :=
  { bornInHealthInstitution := true, hasDocument := false, otherWay := true, explicitConsent := false, unableToConsent := false,
    otherLaw := false, crimePrevention := false, begunBefore := false, date := 20261201 }

/-- Narrow reading. The mother has no document and refuses the fingerprint; a relative could identify her. The rulebook lets the ministry
take it; no ground of the state law is met. Two legal orders, neither yields. -/
theorem conflict : GenuineConflict fingerprintAllowed (biometricsOnlyByLaw False) := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨by simp [biometricsOnlyByLaw, witness], ?_⟩, ⟨true⟩, trivial, by simp⟩, ?_⟩
  · intro e he; cases he
  · intro e he
    simp only [biometricsOnlyByLaw, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [witness]
  · exact unsettled_of_order_ne (by simp [fingerprintAllowed, biometricsOnlyByLaw, protectionLaw]) (fun h => h) (fun h => h)

/-- Wide reading. A cantonal law then prescribes the processing for every person without a document, so nothing collides. -/
theorem no_conflict_if_police_law_reaches : ¬ GenuineConflict fingerprintAllowed (biometricsOnlyByLaw True) := by
  rintro ⟨s, hg⟩
  have hd : s.hasDocument = false := hg.1.1.1.2
  refine not_collide_of_defeated_right (a := fingerprintAllowed) ?_ hg.1
  exact ⟨_, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))),
    Or.inr ⟨trivial, hd⟩⟩

end BihLaw.Findings.Bih2343CrossCheck
