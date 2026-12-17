import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0219, cross-check (MH-465)

Second formalization, written without reading `BihLaw.Findings.Bih0219` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-465 and the text in
`corpus/fbih/zakon-o-zemljisnim-knjigama-federacije-bosne-i-hercegovine/`,
`corpus/fbih/pravilnik-o-postupanju-u-zemljisnoknjiznim-stvarima/` and
`corpus/fbih/zakon-o-stvarnim-pravima/`.

**The law.** Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine (Službene novine Federacije
BiH 19/03, 54/04, 61/22; čl. 69 not amended), part VIII, establishing a land register folio
(uložak) anew (čl. 63–72):

* čl. 69 st. 2: "Prilikom uspostavljanja zemljišnoknjižnog uloška upisuju se ograničenja vlasništva i
  stvarna prava na tuđoj stvari: 1) ako su prijavljena zemljišnoknjižnom uredu, 2) da su dokazana
  javnom ispravom ili javno ovjerenom privatnom ispravom."
* čl. 69 st. 3: "Ukoliko vlasnik nekretnine, odnosno nosilac nekog drugog prava na nekretnini osporava
  prijavljeno ograničenje ili stvarno pravo ili drugo pravo i ukoliko osporavanje učini vjerovatnim, to
  će se zabilježiti u zemljišnu knjigu."
* čl. 41 st. 3 (the owner's consent to an ordinary entry "može biti zamijenjeno sudskom odlukom")
  shows the law treats a decision of an authority as a basis for entry without the owner's consent.

**The bylaw.** Pravilnik o postupanju u zemljišnoknjižnim stvarima (Službene novine Federacije BiH
5/03, 10/07, 80/11, 6/22, 101/23; čl. 17 not amended), of the Federal Minister of Justice "Na temelju
članka 27. stavak 2. i članka 34." of the law (58/02, the High Representative's law of the same title
that 19/03 replaced):

* čl. 17 st. 2 sentence 1: "Ograničenja vlasništva i stvarna prava se prilikom uspostave
  zemljišnoknjižnog uloška upisuju samo ako su prijavljena zemljišnoknjižnom uredu i ako su dokazana
  javnim ispravama čiji sadržaj potiče od vlasnika odnosno nositelja prava izjednačenog sa nekretninom
  ili su od njega priznata."
* čl. 17 st. 2 sentence 2: a contested right "ukoliko je učinjeno vjerojatnim" is secured by a
  zabilježba.

**Zakon o stvarnim pravima** (Službene novine Federacije BiH 66/13, 100/13), čl. 204 st. 2: "Stvarnu
služnost može, pod pretpostavkama određenim zakonom, osnovati nadležni organ vlasti u postupku
izvlaštenja, komasacije, kao i u ostalim slučajevima određenim zakonom." Such a servitude rests on a
public deed (the authority's decision) whose content does not come from the owner.

**The collision.** A folio is established anew. A real servitude on the parcel, established by a final
decision of the competent authority in an expropriation procedure (ZSP čl. 204 st. 2), is reported to
the land register office within the time limit and proved by that decision. The owner neither
acknowledges nor contests it. The law: the servitude is entered (čl. 69 st. 2: reported, proved by a
public deed). The bylaw: it is entered "samo ako" proved by public deeds whose content comes from the
owner or acknowledged by him; neither holds, so it is not entered. A law and its bylaw, neither
yielding: genuine (`conflict`); the law is applied (`law_prevails`). A second witness, a servitude
contract with publicly certified signatures that the owner (a later acquirer) does not acknowledge,
collides too (`conflict_private_deed`): the bylaw admits public deeds only.

**Readings.**

* *"ili su od njega priznata"* agrees with "ograničenja … i stvarna prava" (neuter plural), not with
  "javnim ispravama" (feminine, which would be "priznate"): the bylaw's condition is reported **and**
  (proved by a public deed whose content comes from the owner **or** acknowledged by the owner). The
  witness has neither, so the reading of this clause does not decide the collision.
* *Same object.* The law's "ograničenja vlasništva i stvarna prava na tuđoj stvari" and the bylaw's
  "ograničenja vlasništva i stvarna prava" both name the rights on the parcel other than ownership; a
  real servitude is both. The bylaw's "nositelja prava izjednačenog sa nekretninom" plays no part (the
  witness's parcel has an owner).
* *Both are duties of the land register office.* "upisuju se" (law) obliges it to enter; "upisuju se
  samo ako" (bylaw) forbids entering otherwise. Conduct: the right is entered or not.
* *A decision of an authority is a public deed* ("javna isprava"): a document issued by a body within
  its competence; čl. 41 st. 3 and čl. 64 tač. 6 and 9 of the law treat such decisions as evidence of
  rights.
* *Contest.* Where the owner contests and makes the contest probable, both texts provide for a
  zabilježba (law čl. 69 st. 3, bylaw čl. 17 st. 2 sentence 2). Read conservatively, as removing the
  case from both duties; it is an `Exception` of each, and the witness has no contest.
* *No yields:* neither text says which prevails. The law is the later act (19/03 in force 21 May
  2003; the bylaw 5/03 in force 18 February 2003), but *posterior* does not reach across ranks.
* *Validity.* The bylaw was adopted under 58/02 and kept in force and amended after 19/03 (last
  101/23); it is read as in force. Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0219CrossCheck

open BihLaw

/-- What proves a reported right. -/
inductive Proof where
  /-- a public deed whose content comes from the owner (e.g. a notarial deed of the owner) -/
  | publicDeedOfOwner
  /-- a public deed whose content does not come from the owner (a decision of an authority) -/
  | publicDeedOther
  /-- a private deed with publicly certified signatures ("javno ovjerena privatna isprava") -/
  | certifiedPrivateDeed
  /-- no such deed -/
  | none
  deriving Repr, DecidableEq

/-- A right on a parcel, in the procedure of establishing a land register folio anew. -/
structure Case where
  /-- a land register folio is being established ("prilikom uspostavljanja zemljišnoknjižnog
  uloška") -/
  establishing : Bool
  /-- the right is a restriction of ownership or a real right on another's thing (a servitude, a
  mortgage, …) -/
  limitedRight : Bool
  /-- reported to the land register office ("prijavljena zemljišnoknjižnom uredu") -/
  reported : Bool
  /-- what proves it -/
  proof : Proof
  /-- the owner acknowledges the right ("od njega priznata") -/
  ownerAcknowledges : Bool
  /-- the owner contests the right and makes the contest probable -/
  contestProbable : Bool
  deriving Repr, DecidableEq

/-- What the land register office does with the right. -/
structure Entry where
  /-- the right is entered in the folio -/
  entered : Bool
  deriving Repr, DecidableEq

def zzk (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/03, 54/04, 61/22", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupanju u zemljišnoknjižnim stvarima",
    gazette := "Službene novine Federacije BiH 5/03, 10/07, 80/11, 6/22, 101/23", article }

/-- Proved "javnom ispravom ili javno ovjerenom privatnom ispravom" (law čl. 69 st. 2 tač. 2). -/
def provedForLaw : Proof → Bool
  | .publicDeedOfOwner => true
  | .publicDeedOther => true
  | .certifiedPrivateDeed => true
  | .none => false

/-- Law čl. 69 st. 2. Conditions: a folio being established, a restriction of ownership or a real
right on another's thing, "ako su prijavljena zemljišnoknjižnom uredu", "da su dokazana javnom
ispravom ili javno ovjerenom privatnom ispravom". Duty: "upisuju se". Exception: čl. 69 st. 3, a
contest the owner makes probable (read conservatively). -/
def lawEnters : Norm Case Entry :=
  { source := zzk "čl. 69 st. 2"
    enacted := 20030521
    scope := fun s => s.establishing = true ∧ s.limitedRight = true ∧ s.reported = true ∧
      provedForLaw s.proof = true
    exceptions := [{ source := zzk "čl. 69 st. 3", holds := fun s => s.contestProbable = true }]
    deontic := .duty fun _ c => c.entered = true }

/-- The bylaw's admitting condition: reported and (proved "javnim ispravama čiji sadržaj potiče od
vlasnika" or "od njega priznata"). -/
def admittedByBylaw (s : Case) : Prop :=
  s.reported = true ∧ (s.proof = .publicDeedOfOwner ∨ s.ownerAcknowledges = true)

/-- Bylaw čl. 17 st. 2 sentence 1. Conditions: "prilikom uspostave zemljišnoknjižnog uloška", a
restriction of ownership or a real right, and its admitting condition not met. Duty: not entered
("upisuju samo ako …"). Exception: sentence 2, a contest made probable (secured by a zabilježba;
read conservatively). -/
def bylawRefuses : Norm Case Entry :=
  { source := pravilnik "čl. 17 st. 2"
    enacted := 20030218
    scope := fun s => s.establishing = true ∧ s.limitedRight = true ∧ ¬ admittedByBylaw s
    exceptions := [{ source := pravilnik "čl. 17 st. 2 sentence 2",
                     holds := fun s => s.contestProbable = true }]
    deontic := .duty fun _ c => c.entered = false }

/-- The witness: a real servitude established by an authority's decision in expropriation (ZSP
čl. 204 st. 2), reported and proved by that decision; the owner neither acknowledges nor contests. -/
def witness : Case :=
  { establishing := true, limitedRight := true, reported := true, proof := .publicDeedOther,
    ownerAcknowledges := false, contestProbable := false }

/-- The second witness: a servitude contract with publicly certified signatures, reported; the
owner does not acknowledge it and does not contest. -/
def witnessPrivate : Case :=
  { witness with proof := .certifiedPrivateDeed }

theorem unsettled : ¬ Settled lawEnters bylawRefuses ∧ ¬ Settled bylawRefuses lawEnters :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide_at (s : Case) (h1 : s.establishing = true) (h2 : s.limitedRight = true)
    (h3 : s.reported = true) (h4 : provedForLaw s.proof = true) (h5 : s.proof ≠ .publicDeedOfOwner)
    (h6 : s.ownerAcknowledges = false) (h7 : s.contestProbable = false) :
    Collide lawEnters bylawRefuses s := by
  refine ⟨⟨⟨h1, h2, h3, h4⟩, ?_⟩, ⟨⟨h1, h2, ?_⟩, ?_⟩, ?_⟩
  · intro e he hs
    simp [lawEnters] at he
    subst he
    simp [h7] at hs
  · intro ⟨_, h⟩
    cases h with
    | inl h => exact h5 h
    | inr h => rw [h6] at h; cases h
  · intro e he hs
    simp [bylawRefuses] at he
    subst he
    simp [h7] at hs
  · intro c ⟨ha, hb⟩
    have ha' : c.entered = true := ha
    have hb' : c.entered = false := hb
    rw [ha'] at hb'
    cases hb'

theorem collide : Collide lawEnters bylawRefuses witness :=
  collide_at witness rfl rfl rfl rfl (by decide) rfl rfl

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawEnters bylawRefuses witness :=
  (superior_beats_posterior (a := lawEnters) (b := bylawRefuses) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- A folio is established; a real servitude established by a final expropriation decision is
reported and proved by that decision, and the owner neither acknowledges nor contests it. The law
enters it (čl. 69 st. 2: reported, proved by a public deed); the bylaw forbids entering it (čl. 17
st. 2: the deed's content does not come from the owner, nor did he acknowledge it). -/
theorem conflict : GenuineConflict lawEnters bylawRefuses :=
  ⟨witness, collide, unsettled⟩

/-- A reported servitude contract with publicly certified signatures, not acknowledged by the owner:
the law enters it, the bylaw (public deeds only) does not. -/
theorem conflict_private_deed : GenuineConflictAt lawEnters bylawRefuses witnessPrivate :=
  ⟨collide_at witnessPrivate rfl rfl rfl rfl (by decide) rfl rfl, unsettled⟩

/-- Control: where the owner acknowledges the right, the bylaw does not refuse it, and they do not
collide. -/
theorem no_collision_if_acknowledged (s : Case) (h : s.ownerAcknowledges = true) :
    ¬ Collide lawEnters bylawRefuses s := by
  intro ⟨ha, hb, _⟩
  exact hb.1.2.2 ⟨ha.1.2.2.1, Or.inr h⟩

end BihLaw.Findings.Bih0219CrossCheck
