import BihLaw.Defeasible

/-!
# BIH-2118 (rejected): staff data of state institutions: to be published (state Zakon o slobodi pristupa informacijama čl. 14 st. 1, st. 2 tač. b) against the register of employees, whose personal data are not public (state Zakon o državnoj službi čl. 62a st. 5)

Formalized in MH-1557.

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).
* Čl. 14 st. 1: 'Institucija BiH dužna je na svojoj internetskoj stranici ili na drugi pogodan način redovno objavljivati i ažurirati informacije iz svog djelokruga rada …'
* Čl. 14 st. 2 tač. b: this includes 'informacije o zaposlenima (ime i prezime, radno mjesto, stepen školske spreme, iznos plaće i kontakt-informacije)'.
* Čl. 19 st. 3: the restriction for privacy 'se ne primjenjuje na informacije o imenima zaposlenih … njihovim plaćama … kao i njihove kvalifikacije'.

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24).
* Čl. 62a st. 4: the register holds data on name, 'obrazovanju i stručnom usavršavanju, vještinama, postavljenjima, razrješenjima, stažu i iskustvu, plaćama i naknadama', and others.
* Čl. 62a st. 5: 'Lični podaci koji se vode u Registru zaposlenih, osim imena i prezimena, nisu javni.'

**If the two collide, the later rule prevails**, and here that is the register's. Both are state laws, and neither names the other. Čl. 62a was inserted by 18/24, in force from 23. 3. 2024; ZOSPI is of 2023. *Lex
specialis* does not point back: čl. 14 also covers staff who are not in the register, such as police officers (čl. 62a st. 3), and data held before it is set up, while the register also holds data čl. 14 does not
list, such as nationality or marks. The conditions cross, so *lex posterior* alone orders the two (`settled`, `not_genuine`). The duty to publish names stays untouched ('osim imena i prezimena').

**If čl. 62a protects only the register, they do not collide.** The institution can then publish the same items from another source, such as its payroll (`no_collision_if_only_the_register`).

**What the rejection rests on.** A genuine conflict needs another reading: that čl. 14 st. 2 tač. b is special for the publication of staff data, compared only among the data of the register
(`conflict_if_publication_is_special`). It is not taken, because čl. 14 is not limited to that register. Whether the register has been set up (čl. 62a st. 8: within two years) was not checked; before that nothing
falls under st. 5.
-/

namespace BihLaw.Findings.Bih2118

open BihLaw

/-- An item of data on an employee of a state institution. -/
structure StaffDatum where
  /-- name, post, level of education, pay or contact information (ZOSPI čl. 14 st. 2 tač. b) -/
  listed : Bool
  /-- personal data kept in the register of employees (ZDS čl. 62a st. 4) -/
  inRegister : Bool
  /-- an exception of ZOSPI restricts access to it (čl. 19) -/
  restricted : Bool
  /-- it is the name (ZDS čl. 62a st. 5) -/
  name : Bool
  deriving DecidableEq, Repr

/-- Conduct: whether the institution publishes the item, and whether it takes it from the register. -/
structure Handling where
  published : Bool
  fromRecord : Bool
  deriving DecidableEq, Repr

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

def other (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article }

/-- ZOSPI čl. 14 st. 1, st. 2 tač. b (quoted above). Condition: one of the items listed. Exception: a restriction of čl. 19. `date`: the day ZOSPI entered into force (the eighth day after its publication in 2023). -/
def publish (date : Nat) : Norm StaffDatum Handling :=
  { source := zospi "čl. 14 st. 1, st. 2 tač. b"
    enacted := date
    scope := fun d => d.listed = true
    exceptions := [{ source := zospi "čl. 19", holds := fun d => d.restricted = true }]
    deontic := .duty fun _ c => c.published = true }

/-- ZDS čl. 62a st. 5 (quoted above). Condition: personal data of the register. Exception: 'osim imena i prezimena'. In force from 23. 3. 2024 (18/24). -/
def notPublic : Norm StaffDatum Handling :=
  { source := other "čl. 62a st. 5"
    enacted := 20240323
    scope := fun d => d.inRegister = true
    exceptions := [{ source := other "čl. 62a st. 5", holds := fun d => d.name = true }]
    deontic := .duty fun _ c => c.published = false }

/-- The pay of a civil servant, kept in the register; no exception restricts it. -/
def witness : StaffDatum := ⟨true, true, false, false⟩

/-- As worded, the two collide there. -/
theorem collide (date : Nat) : Collide (publish date) notPublic witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, fun c h => ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h
  · intro e he
    rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h
  · exact Bool.noConfusion (h.1.symm.trans h.2)

/-- **The rejection**: the later rule of the register prevails, and čl. 14 is not the narrower one, since it also covers staff and data outside the register. -/
theorem settled {date : Nat} (hz : 0 < date) (hd : date < 20240323) : Settled notPublic (publish date) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [publish, notPublic, zospi, other], hz, hd⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 { witness with inRegister := false } rfl)
  | posterior => exact Nat.lt_asymm hd hp.2.2.2.2
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, publish, notPublic, zospi, other])
    · cases h
    · exact h
  | express => exact hp.elim id And.left

theorem not_genuine {date : Nat} (hz : 0 < date) (hd : date < 20240323) : ¬ GenuineConflict (publish date) notPublic :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr (settled hz hd)) h

/-! ## The other readings -/

/-- Čl. 62a st. 5 read as protecting the register only: the item may not be published from it. -/
def registerOnly : Norm StaffDatum Handling :=
  { notPublic with deontic := .duty fun _ c => ¬ (c.published = true ∧ c.fromRecord = true) }

/-- Publishing the item from another source honours both. -/
theorem no_collision_if_only_the_register (date : Nat) (d : StaffDatum) : ¬ Collide (publish date) registerOnly d :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, fun h' => Bool.noConfusion h'.2⟩

/-- The duty to publish compared only among the data of the register (**not** the reading taken). -/
def publishFromRegister (date : Nat) : Norm StaffDatum Handling :=
  { publish date with scope := fun d => d.listed = true ∧ d.inRegister = true }

theorem conflict_if_publication_is_special {date : Nat} (hz : 0 < date) (hd : date < 20240323) :
    GenuineConflict (publishFromRegister date) notPublic := by
  have hc := collide date
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, hc.1.2⟩, hc.2⟩, ?_⟩
  exact unsettled_specialis_posterior (a := publishFromRegister date) (b := notPublic)
    ⟨rfl, rfl, fun _ h => h.2, { witness with listed := false }, rfl, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by simp [publishFromRegister, publish, notPublic, zospi, other], hz, hd⟩

end BihLaw.Findings.Bih2118
