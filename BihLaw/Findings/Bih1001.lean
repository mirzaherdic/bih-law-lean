import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1001: the teaching base in a faculty's teaching council (ZDK Zakon o visokom obrazovanju čl. 70 st. 1) vs a council of the unit's own staff and students (Zakon o Javnoj ustanovi Univerzitet u Zenici čl. 21b st. 2): decided by the higher education law's own clauses

Rejected in MH-903.

* Zakon o visokom obrazovanju (ZVO; Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26),
  čl. 70 st. 1: '… čine ga svi nastavnici i po jedan predstavnik saradnika matičnih katedri te organizacione jedinice u radnom odnosu,
  nastavna baza organizacione jedinice, kao i izabrani studenti.'
* Zakon o Javnoj ustanovi Univerzitet u Zenici (Službene novine Zeničko-dobojskog kantona 1/18 – prečišćeni tekst, 10/18, 13/21, 12/26),
  čl. 21b st. 2: 'Vijeće čine nastavnici i predstavnici saradnika, koji su u radnom odnosu u organizacionoj jedinici …, kao i
  predstavnici studenata u skladu sa Statutom Univerziteta.'

**What decides the pair.** The later law says where other laws of the field still apply. ZVO čl. 155: 'Na pitanja koja nisu bliže
uređena ovim zakonom, adekvatno se primjenjuje Okvirni zakon, Zakon o ustanovama …, kao i drugi propisi koji uređuju ovu oblast.' The
University law is such a regulation, and who sits in the council is a question ZVO čl. 70 regulates in detail. ZVO čl. 156 st. 1 speaks to
the institutions that already existed, the University of Zenica among them: 'Postojeće visokoškolske ustanove obavezne su uskladiti svoju
organizaciju, rad, opće akte i ugovore o radu sa ovim zakonom'. An institution told to bring its organisation into line with the ZVO
cannot be left under an older rule on the same organ. Neither clause names the University law, so this is a reading (čl. 155
*a contrario*, supported by čl. 156 st. 1); without it the pair is unsettled (`genuine_without_clause`).

**The history agrees.** The University law's čl. 21b was inserted by 6/09 (item 80), published in the same issue as the
higher education law of 2009 (item 79), whose article on the council it follows. ZVO čl. 158 st. 2 ended that law, and čl. 70 rewrote the
composition.

Modelling choices.
* Situation: the teaching council of a faculty or academy in the canton is constituted after the ZVO entered into force (15 July 2022).
* Conduct: whether the unit's teaching base has a seat. The candidate's reading of 'nastavna baza' (the institutions of čl. 6a of the
  University law) and of čl. 21b st. 2 as a closed list is kept: it is the reading on which the texts collide.
-/

namespace BihLaw.Findings.Bih1001

/-- A teaching council being constituted. -/
structure Council where
  /-- the unit belongs to the University of Zenica -/
  ofZenica : Bool
  /-- the unit has a teaching base -/
  hasBase : Bool

def zvoSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article := article }

def universitySource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o Javnoj ustanovi Univerzitet u Zenici",
    gazette := "Službene novine Zeničko-dobojskog kantona 1/18 – prečišćeni tekst, 10/18, 13/21, 12/26",
    article := article }

/-- ZVO čl. 155 with čl. 156 st. 1 (quoted above): other regulations of the field apply to questions the ZVO does not regulate in
detail. `regulated`: the situations whose question the ZVO regulates. -/
def zvoFirst {S : Type} (regulated : S → Prop) : Exception S :=
  { source := zvoSource "čl. 155, čl. 156 st. 1", holds := regulated }

/-- ZVO čl. 70 st. 1. Conditions encoded: the unit has a teaching base. Compliant: the base has a seat. In force 15 July 2022 (čl. 159,
the eighth day after 7 July 2022). -/
def higherEducationLaw : Norm Council Bool :=
  { source := zvoSource "čl. 70 st. 1"
    enacted := 20220715
    scope := fun c => c.hasBase = true
    deontic := .duty fun _ seat => seat = true }

/-- University law čl. 21b st. 2. Conditions encoded: a unit of the University of Zenica (with a teaching base: a council without one
raises no question about its seat). Compliant: no seat for the base. In force 5 May 2009 (6/09). The exceptions are a parameter, to
show what the ZVO's clauses change. -/
def universityLaw (exceptions : List (Exception Council)) : Norm Council Bool :=
  { source := universitySource "čl. 21b st. 2"
    enacted := 20090505
    scope := fun c => c.hasBase = true ∧ c.ofZenica = true
    exceptions := exceptions
    deontic := .duty fun _ seat => seat = false }

/-- The composition of a council with a teaching base is regulated by ZVO čl. 70 st. 1. -/
def composition : Exception Council := zvoFirst fun c => higherEducationLaw.scope c

/-- The rejection: where ZVO čl. 70 st. 1 governs, the University law's rule does not, so the two are in no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict (universityLaw [composition]) higherEducationLaw :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨composition, List.mem_singleton.mpr rfl, h.1.2.1.1⟩) h

/-- Without the clauses the pair would be a genuine conflict (the Medical Faculty in Zenica): *specialis* for the University law,
*posterior* for the ZVO. The rejection rests on the clauses. -/
theorem genuine_without_clause : GenuineConflict (universityLaw []) higherEducationLaw :=
  ⟨⟨true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Bool.noConfusion ((show false = _ from h.1.symm).trans h.2)⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.1, ⟨false, true⟩, rfl, fun h => Bool.noConfusion h.2⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih1001
