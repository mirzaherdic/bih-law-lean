import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1758, cross-check (MH-1543)

Second formalization, written without reading `BihLaw.Findings.Bih1758` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in
`corpus/canton-zapadnohercegovacki/zakon-o-policijskim-sluzbenicima-zupanije-zapadnohercegovacke/`
and `corpus/state/zakon-o-zastiti-tajnih-podataka/`.

**The cantonal law.** Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine Županije
Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25):

* čl. 37 st. 1: "Policijski službenik čuvat će sve povjerljive podatke i materijale do kojih dođe,osim kada
  obavljanje dužnosti ili zakonske odredbe zahtijevaju drugačije."
* čl. 37 st. 2: the minister's regulation covers "podacima koji su određeni kao povjerljivi".
* čl. 37 st. 3: "Ministar može iz valjanog razloga ili po zahtjevu ovlaštenog tijela osloboditi sadašnjeg ili bivšeg
  policijskog službenika obveze čuvanja povjerljivih podataka."
* čl. 37 st. 4: the duty of st. 1 continues after the employment ends.

**The state law.** Zakon o zaštiti tajnih podataka (54/05, 12/09):

* čl. 11 st. 1: "Svi zvaničnici iz člana 5., odnosno člana 6. Zakona, kao i ostali zvaničnici i zaposlenici, koji
  imaju zakonsko ovlaštenje za pristup tajnim podacima, imaju obavezu čuvati tajnim podatke sve do skidanja oznake
  tajnosti s njih bez obzira na to kako su do njih došli, a to važi i nakon isteka njihovog mandata, prestanka
  radnog odnosa, …"
* čl. 2: it binds "organi uprave na svim drugim nivoima vlasti … kao i zaposlenici u tim organima".
* čl. 4 tač. a: secret data concern public security, defence, foreign affairs or intelligence and security, and carry
  a marking set by an authorised person. Čl. 4 tač. h: keeping them is "sprečavanje njihovog otkrivanja … od
  neovlaštene osobe".
* čl. 7 st. 1, čl. 64 st. 1: access to INTERNO for everyone who works in the body, to higher levels with a clearance.
* čl. 9: data marked in order to hide a crime or another illegality cannot be secret (an exception).
* čl. 12 st. 1: data of other states and organisations follow the agreement with them; left out of the duty's scope.
* čl. 22 and 25: secrecy ends on a date, with an event, after a time, or when the authorised person revokes it, with
  written reasons. The release of one officer is none of these: the marking stays.

**The collision.** The minister releases the officer from the duty of secrecy while the marking stands. The cantonal
law then lets the officer stop keeping the data; the state law still forbids disclosure to an unauthorised person.

**Readings.**

* The release is read as written: st. 3 frees from the duty to keep data without setting any class of data apart, and
  st. 2 of the same article speaks of data with a level. `no_collision_if_unmarked_only` shows that
  nothing collides if the release is read as reaching unmarked data only; the text has no such limit.
* What the release permits is disclosure to anyone. Sharing with a cleared user keeps the state duty (čl. 65 to 67 set
  its own conditions) and is no part of the collision.
* 'iz valjanog razloga' is for the minister to determine (`valjanRazlog`). St. 3 has a second, alternative ground,
  the request of
  an authorised body, which needs no such term (`conflict_on_request`).

**Priority.** Two legal orders: neither *specialis* nor *posterior* applies. Neither article yields. Čl. 87 st. 2 of
the state law ("Do usaglašavanja zakona … trenutno važeći propisi primjenjivat će se uporedo sa Zakonom, a u slučaju
različitih rješenja, primjenjivat će se odredbe ovoga zakona") speaks of regulations in force when it was enacted in
2005; the cantonal law is later. If it is applied all the same, it names the state norm as the one to apply, which
makes the cantonal norm unlawful where it collides but does not settle the pair: `conflict_with_priority_clause`.
-/

namespace BihLaw.Findings.Bih1758CrossCheck

open BihLaw

/-- Levels of secrecy (state law čl. 19). -/
inductive Stepen where
  | interno
  | povjerljivo
  | tajno
  | vrloTajno
  deriving Repr, DecidableEq

def Stepen.rang : Stepen → Nat
  | .interno => 0
  | .povjerljivo => 1
  | .tajno => 2
  | .vrloTajno => 3

/-- One officer, one piece of data. -/
structure Situation where
  /-- a police officer of the canton's police body, now or formerly (čl. 2, čl. 37 st. 3 'sadašnjeg ili bivšeg') -/
  policijskiSluzbenik : Bool
  /-- the employment has ended; both norms go on applying -/
  bivsi : Bool
  /-- confidential data the officer came by (čl. 37 st. 1 'povjerljive podatke … do kojih dođe') -/
  povjerljivPodatak : Bool
  /-- the minister has released the officer from the duty of secrecy for the data (čl. 37 st. 3) -/
  ministarOslobodio : Bool
  /-- an authorised body asked for the release (čl. 37 st. 3) -/
  zahtjevOvlastenogTijela : Bool
  /-- the data concern public security, defence, foreign affairs or intelligence and security (state čl. 4 tač. a) -/
  oblastSigurnosti : Bool
  /-- the marking an authorised person set; `none` when there is none or it has been removed -/
  oznaka : Option Stepen
  /-- secrecy has ended by date, event, lapse of time or revocation (state čl. 25 st. 1) -/
  tajnostPrestala : Bool
  /-- the highest level the officer's clearance covers; `none` without one (state čl. 64 st. 1) -/
  dozvola : Option Stepen
  /-- data of another state or an international organisation (state čl. 12) -/
  straniPodatak : Bool
  /-- secrecy was set to hide a crime, an abuse, another illegality or an error (state čl. 9) -/
  prikrivaNezakonitost : Bool

/-- What the officer does with the data. -/
inductive Postupak where
  | cuva
  | dajeOvlastenomKorisniku
  | otkrivaNeovlastenoj
  deriving Repr, DecidableEq

/-- Legal authority for access: INTERNO for all who work in the body (state čl. 7 st. 1), higher levels with a
clearance for that level (čl. 64 st. 1). -/
def ovlastenZaPristup (s : Situation) (l : Stepen) : Prop :=
  l = .interno ∨ ∃ d, s.dozvola = some d ∧ l.rang ≤ d.rang

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački"
    rank := .law
    act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25"
    article := "čl. 37 st. 3" }

def stateSource : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o zaštiti tajnih podataka"
    gazette := "Službeni glasnik BiH 54/05, 12/09"
    article := "čl. 11 st. 1" }

/-- 'iz valjanog razloga' (čl. 37 st. 3): the minister determines whether there is one. -/
def valjanRazlog : OpenTerm Situation :=
  { term := "iz valjanog razloga"
    source := cantonalSource
    decidedBy := "the canton's minister of the interior"
    why := "the law gives no list or measure of valid reasons" }

/-- Čl. 37 st. 3: "Ministar može iz valjanog razloga ili po zahtjevu ovlaštenog tijela osloboditi sadašnjeg ili
bivšeg policijskog službenika obveze čuvanja povjerljivih podataka." Conditions: a present or former officer,
confidential data the officer came by, the
minister's release, and one of the two grounds. The released officer is free of the duty to keep the data. -/
def release : Norm Situation Postupak :=
  { source := cantonalSource
    scope := fun s =>
      s.policijskiSluzbenik = true ∧ s.povjerljivPodatak = true ∧ s.ministarOslobodio = true ∧
        (valjanRazlog.Holds s ∨ s.zahtjevOvlastenogTijela = true)
    deontic := .permission fun _ _ => True }

/-- State law čl. 9: "Ne može imati karakter tajnosti onaj podatak kojem se tajnost određuje s namjerom prikrivanja
izvršenog krivičnog djela, …". -/
def hidingIllegality : Exception Situation :=
  { source := { stateSource with article := "čl. 9" }
    holds := fun s => s.prikrivaNezakonitost = true }

/-- State law čl. 11 st. 1, with čl. 2, 4, 7, 12, 25 and 64: an employee of a body at any level with legal authority
for access, data of the security field still marked, whose secrecy has not ended, not data under an international
agreement. It applies however the data were obtained and after the employment ends, so `bivsi` is no condition. The
officer must not disclose them to an unauthorised person (čl. 4 tač. h). -/
def keepSecret : Norm Situation Postupak :=
  { source := stateSource
    enacted := 20050817
    scope := fun s =>
      s.policijskiSluzbenik = true ∧ s.oblastSigurnosti = true ∧ s.tajnostPrestala = false ∧
        s.straniPodatak = false ∧ ∃ l, s.oznaka = some l ∧ ovlastenZaPristup s l
    exceptions := [hidingIllegality]
    deontic := .duty fun _ c => c ≠ .otkrivaNeovlastenoj }

/-- A former officer of the canton's police, cleared for POVJERLJIVO, holds data on public security marked
POVJERLJIVO. The marking has not been removed. The minister releases the officer from the duty of secrecy. -/
def witness : Situation :=
  { policijskiSluzbenik := true
    bivsi := true
    povjerljivPodatak := true
    ministarOslobodio := true
    zahtjevOvlastenogTijela := false
    oblastSigurnosti := true
    oznaka := some .povjerljivo
    tajnostPrestala := false
    dozvola := some .povjerljivo
    straniPodatak := false
    prikrivaNezakonitost := false }

theorem keepSecret_witness : keepSecret.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, .povjerljivo, rfl, Or.inr ⟨.povjerljivo, rfl, Nat.le_refl _⟩⟩, ?_⟩
  intro e he
  have h : e = hidingIllegality := by simpa [keepSecret] using he
  subst h
  simp [hidingIllegality, witness]

/-- Neither norm is settled over the other: two legal orders, and neither article yields. -/
theorem unsettled : ¬ Settled release keepSecret ∧ ¬ Settled keepSecret release :=
  unsettled_of_order_ne (by simp [release, keepSecret, cantonalSource, stateSource]) (fun h => h) (fun h => h)

/-- **The conflict.** In `witness`, if the minister has found a valid reason, čl. 37 st. 3 of the cantonal law
applies: a former officer, confidential data, a release. Čl. 11 st. 1 of the state law applies too: an employee
cleared for the level, data still marked, and the duty outlasts the employment. The first lets the officer disclose
the data to an unauthorised person, the second forbids it. -/
theorem conflict (h : Determined [valjanRazlog] witness) : GenuineConflict release keepSecret := by
  have hr : valjanRazlog.Holds witness := h _ (List.mem_singleton.2 rfl)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl hr⟩, keepSecret_witness,
    .otkrivaNeovlastenoj, trivial, fun hn => hn rfl⟩, unsettled⟩

/-- The same officer, released on the request of an authorised body. -/
def witnessOnRequest : Situation := { witness with zahtjevOvlastenogTijela := true }

/-- On the second ground of čl. 37 st. 3 the conflict needs no open term. -/
theorem conflict_on_request : GenuineConflict release keepSecret := by
  refine ⟨witnessOnRequest, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr rfl⟩, ?_,
    .otkrivaNeovlastenoj, trivial, fun hn => hn rfl⟩, unsettled⟩
  refine ⟨⟨rfl, rfl, rfl, rfl, .povjerljivo, rfl, Or.inr ⟨.povjerljivo, rfl, Nat.le_refl _⟩⟩, ?_⟩
  intro e he
  have h : e = hidingIllegality := by simpa [keepSecret] using he
  subst h
  simp [hidingIllegality, witnessOnRequest, witness]

/-- The state norm with the priority of its čl. 87 st. 2 read as reaching this cantonal law too. -/
def keepSecretWithClause : Norm Situation Postupak :=
  { keepSecret with outranks := fun src => src.act = cantonalSource.act }

/-- Čl. 87 st. 2 changes nothing: it would tell which norm to apply, not make the cantonal one lawful. -/
theorem conflict_with_priority_clause (h : Determined [valjanRazlog] witness) :
    GenuineConflict release keepSecretWithClause := by
  have hr : valjanRazlog.Holds witness := h _ (List.mem_singleton.2 rfl)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl hr⟩, keepSecret_witness,
    .otkrivaNeovlastenoj, trivial, fun hn => hn rfl⟩,
    unsettled_of_order_ne (by simp [release, keepSecretWithClause, keepSecret, cantonalSource, stateSource])
      (fun h => h) (fun h => h)⟩

/-- The release read as reaching only data without a marking, a limit čl. 37 st. 3 does not state. -/
def releaseUnmarkedOnly : Norm Situation Postupak :=
  { release with scope := fun s => release.scope s ∧ s.oznaka = none }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_unmarked_only (s : Situation) : ¬ Collide releaseUnmarkedOnly keepSecret s := by
  intro ⟨ha, hb, _⟩
  obtain ⟨_, _, _, _, l, hl, _⟩ := hb.1
  have hn : s.oznaka = none := ha.1.2
  rw [hn] at hl
  cases hl

/-- Control: once the marking is removed the state duty ends and nothing collides. -/
theorem no_collision_once_marking_removed (s : Situation) (h : s.oznaka = none) :
    ¬ Collide release keepSecret s := by
  intro ⟨_, hb, _⟩
  obtain ⟨_, _, _, _, l, hl, _⟩ := hb.1
  rw [h] at hl
  cases hl

end BihLaw.Findings.Bih1758CrossCheck
