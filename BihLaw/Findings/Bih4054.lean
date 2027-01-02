import BihLaw.Findings.Bih4052

/-!
# BIH-4054: a document marked secret is to be handed to the financial investigators, and secrecy is no ground to refuse (RS Zakon o oduzimanju imovine čl. 13 st. 3, 4) vs access to secret data only with a clearance (state Zakon o zaštiti tajnih podataka čl. 10, 34 st. 1)

Formalized in MH-3546.

**The RS law** (65/18), čl. 13 st. 3: ministries, administrations, municipalities, public companies, 'привредна друштва, те други органи и организације, дужни су да Јединици омогуће увид, приступ и преузимање података из њихових електронских база, као и увид
и доставу евиденција, докумената, података и других предмета'. The Unit is the one of the Ministry of the Interior (čl. 6 st. 1); it gathers the evidence of a financial investigation (čl. 9, 11). St. 4: 'Увид и достава из става 3. овог члана не може се
ускратити позивањем на обавезу чувања пословне, службене, државне, односно војне тајне.'

**The state law** (54/05, 12/09) binds entity bodies, companies and their employees (čl. 2). Čl. 10: access 'moguć je samo uz uslove utvrđene Zakonom'. Čl. 34 st. 1: for POVJERLJIVO, TAJNO and VRLO TAJNO a clearance is issued. Čl. 64 st. 1: access at the
degree named in the clearance 'imaju samo osobe koje su dobile dozvolu'. Čl. 66 tač. b: data are passed to another body only if those who will have access hold a clearance of that degree. Without one: the persons of čl. 5 (judges, prosecutors and others; no
police), of čl. 6 for INTERNO and POVJERLJIVO (also heads of some bodies), and the staff for INTERNO (čl. 7). The witness is TAJNO, so none of these covers the Unit. Čl. 65 adds that the head of the body that set the secrecy agrees in writing
(`conflict_without_consent`). Čl. 9: data marked to hide an offence or an abuse have no secrecy (an `Exception`).

**Readings of st. 4** (`Reading`):
* `.noObjection`, the theorem's: the holder cannot withhold the document because the law on secrecy forbids handing it over. The conditions of čl. 64 to 66 are the content of the duty to keep the secret, so relying on them is relying on that duty.
* `.clearanceStays`: st. 4 takes away the objection that the thing is secret, not the one that this person has no clearance. Then the holder may wait for a cleared officer and nothing collides (`no_collision_if_clearance_objection_stays`). Čl. 10 st. 2 of the
  RS law, which treats the data of the investigation as secret under the law on secrecy, shows that the act reckons with that law. This is the main objection.

**Priority.** Two legal orders; no clause of the RS law gives way. The state law's čl. 87 st. 2 prefers it to 'trenutno važeći propisi', the regulations in force in 2005 (as in BIH-1753).
-/

namespace BihLaw.Findings.Bih4054

open Bih4052 (lawSource)

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka", gazette := "Službeni glasnik BiH 54/05, 12/09", article }

/-- The degrees of secrecy (state law čl. 19). -/
inductive Degree where
  | interno
  | povjerljivo
  | tajno
  | vrloTajno
  deriving Repr, DecidableEq

/-- A document held by a body or company of čl. 13 st. 3 and wanted by the Unit in a financial investigation. -/
structure Request where
  /-- the Unit needs it as evidence in a financial investigation (čl. 9 st. 2, 11 st. 3, 13 st. 3) -/
  forInvestigation : Bool
  /-- the degree an authorised person marked it with under the state law; `none` if it has no marking -/
  marking : Option Degree
  /-- somebody in the Unit holds a clearance for that degree, or needs none (čl. 5 to 7) -/
  unitCleared : Bool
  /-- the head of the body that set the secrecy agreed in writing (čl. 65) -/
  consent : Bool
  /-- it was marked to hide an offence or an abuse (čl. 9) -/
  setToConceal : Bool
  deriving Repr

inductive Conduct where
  | withhold
  /-- hands it to somebody in the Unit entitled to access; possible only if there is one -/
  | toCleared
  | toUncleared
  deriving Repr, DecidableEq

inductive Reading where
  | noObjection
  | clearanceStays
  deriving Repr, DecidableEq

/-- What can be done: nobody can be handed the document as a cleared officer if the Unit has none. -/
def Possible (s : Request) (c : Conduct) : Prop := c = .toCleared → s.unitCleared = true

/-- Čl. 13 st. 3 and 4 (quoted above). On the second reading the holder may withhold a marked document while the state law's conditions are not met. -/
def handOver (r : Reading) : Norm Request Conduct :=
  { source := lawSource "čl. 13 st. 3, 4"
    scope := fun s => s.forInvestigation = true
    deontic := .duty fun s c => Possible s c ∧
      (c = .withhold → r = .clearanceStays ∧ s.marking ≠ none ∧ (s.unitCleared = false ∨ s.consent = false)) }

/-- State law čl. 10 with čl. 34 st. 1, 64 st. 1, 65 and 66 tač. b (quoted above): a marked document is made available to another body only through a person entitled to access and with the consent of the head of the body that set the secrecy. -/
def onlyCleared : Norm Request Conduct :=
  { source := stateSource "čl. 10, 34 st. 1"
    scope := fun s => s.marking ≠ none
    exceptions := [{ source := stateSource "čl. 9", holds := fun s => s.setToConceal = true }]
    deontic := .duty fun s c => c = .withhold ∨ (c = .toCleared ∧ s.consent = true) }

/-- A document marked TAJNO; nobody in the Unit has a clearance for it; its author has agreed. -/
def witness : Request := ⟨true, some .tajno, false, true, false⟩

/-- The Unit has a cleared officer, but the body that set the secrecy refuses its consent. -/
def refusedConsent : Request := ⟨true, some .tajno, true, false, false⟩

theorem state_applies (s : Request) (hm : s.marking ≠ none) (hc : s.setToConceal = false) : onlyCleared.applies s := by
  refine ⟨hm, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion (hc.symm.trans hh)
  | tail _ h => cases h

theorem unsettled (r : Reading) : ¬ Settled (handOver r) onlyCleared ∧ ¬ Settled onlyCleared (handOver r) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- The witness in words: a company in Republika Srpska holds a contract for police equipment marked TAJNO, which shows payments to the person under financial investigation. The Unit asks for it; nobody in the Unit has a clearance for that degree. The RS
law has the company hand it over and bars it from relying on secrecy; the state law lets only a person with a clearance have it. -/
theorem conflict : GenuineConflict (handOver .noObjection) onlyCleared :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, state_applies _ (fun h => nomatch h) rfl, by
    rintro c ⟨⟨hp, hw⟩, h | ⟨h, _⟩⟩
    · exact Reading.noConfusion (hw h).1
    · exact Bool.noConfusion (hp h)⟩, unsettled _⟩

/-- Also with a cleared officer, if the head of the body that set the secrecy refuses the written consent of čl. 65. -/
theorem conflict_without_consent : GenuineConflict (handOver .noObjection) onlyCleared :=
  ⟨refusedConsent, ⟨Norm.applies_of_no_exceptions rfl rfl, state_applies _ (fun h => nomatch h) rfl, by
    rintro c ⟨⟨_, hw⟩, h | ⟨_, h⟩⟩
    · exact Reading.noConfusion (hw h).1
    · exact Bool.noConfusion h⟩, unsettled _⟩

/-! ## Controls -/

/-- If the objection that the state law's conditions are not met stays open, the holder can wait for them and nothing collides. -/
theorem no_collision_if_clearance_objection_stays (s : Request) : ¬ Collide (handOver .clearanceStays) onlyCleared s := by
  rintro ⟨_, hs, h⟩
  cases hu : s.unitCleared
  · exact h .withhold ⟨⟨fun h => Conduct.noConfusion h, fun _ => ⟨rfl, hs.1, .inl hu⟩⟩, .inl rfl⟩
  · cases hc : s.consent
    · exact h .withhold ⟨⟨fun h => Conduct.noConfusion h, fun _ => ⟨rfl, hs.1, .inr hc⟩⟩, .inl rfl⟩
    · exact h .toCleared ⟨⟨fun _ => hu, fun h => Conduct.noConfusion h⟩, .inr ⟨rfl, hc⟩⟩

/-- With a cleared officer and the consent, both laws are kept on either reading. -/
theorem no_collision_if_conditions_met (r : Reading) (s : Request) (hu : s.unitCleared = true) (hc : s.consent = true) :
    ¬ Collide (handOver r) onlyCleared s :=
  fun h => h.2.2 .toCleared ⟨⟨fun _ => hu, fun h => Conduct.noConfusion h⟩, .inr ⟨rfl, hc⟩⟩

end BihLaw.Findings.Bih4054
