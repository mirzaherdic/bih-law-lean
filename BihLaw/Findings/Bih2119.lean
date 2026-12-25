import BihLaw.Defeasible

/-!
# BIH-2119 (rejected): sessions of the Governing Board of the Central Bank: to be published (state Zakon o slobodi pristupa informacijama čl. 14 st. 1, st. 2 tač. e) against the secrecy of the debates (state Zakon o Centralnoj banci čl. 15 st. 1)

Formalized in MH-1557.

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).
* Čl. 14 st. 1: 'Institucija BiH dužna je na svojoj internetskoj stranici ili na drugi pogodan način redovno objavljivati i ažurirati informacije iz svog djelokruga rada …'
* Čl. 14 st. 2 tač. e: this includes 'informacije o sjednicama, dnevnom redu, zaključcima i zapisnicima sa sjednica'.
* Čl. 5 tač. c: information is content 'zabilježen u bilo kojoj formi'.
* Čl. 19 st. 4 tač. d: access can be restricted where serious harm to 'ekonomske, monetarne i tečajne politike' can be expected.

Zakon o Centralnoj banci Bosne i Hercegovine (ZCB; Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07).
* Čl. 15 st. 1: 'Rasprave sjednica Upravnog vijeća su tajne. Upravno vijeće može odlučiti da objelodani rezultate svojih rasprava.' St. 2: 'Na svakoj sjednici Upravnog vijeća se vodi zapisnik'.

**The conclusions do not collide.** Čl. 15 lets the Board decide to disclose the results. A Bank whose Board so decides and publishes the conclusions honours both laws (`conclusions_do_not_collide`). The same holds
if 'informacije o … zapisnicima' asks only for word that minutes exist.

**For the content of the minutes, the later law prevails.** Both are state laws, and neither names the other. ZOSPI is of 2023, čl. 15 of 1997; no amending act changed it. *Lex specialis* does not point back: the
secrecy covers one body, but also what was said and never recorded, which is no information under ZOSPI. The conditions cross, so *lex posterior* alone orders the two (`settled`, `not_genuine`). Where publication
would seriously harm monetary policy, čl. 19 st. 4 tač. d restricts it.

**What the rejection rests on.** A genuine conflict needs another reading: that čl. 15 is special for the Board, compared only among its recorded debates (`conflict_if_compared_by_records`). It is not taken, because
čl. 15 st. 1 is not limited to them. A secrecy of čl. 15 read as one of 'propisima kojima se uređuje oblast tajnih podataka' would leave ZOSPI (čl. 2 st. 2), and nothing would collide.
-/

namespace BihLaw.Findings.Bih2119

open BihLaw

/-- Something said or decided at a session of a body of a state institution. -/
structure SessionContent where
  /-- it is recorded in the minutes or another document of the session (ZOSPI čl. 5 tač. c, čl. 14 st. 2 tač. e) -/
  recorded : Bool
  /-- it belongs to a debate of the Governing Board of the Central Bank (ZCB čl. 15 st. 1) -/
  boardDebate : Bool
  /-- an exception of ZOSPI restricts access to it, such as serious harm to monetary policy (čl. 19) -/
  restricted : Bool
  deriving DecidableEq, Repr

/-- Conduct: the Board decides to disclose the results; the results are published; the debate itself is published. -/
structure Handling where
  boardDecides : Bool
  resultsPublished : Bool
  debatePublished : Bool
  deriving DecidableEq, Repr

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

def other (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article }

/-- ZOSPI čl. 14 st. 1, st. 2 tač. e (quoted above). Condition: recorded content of a session. Exception: a restriction of čl. 19. Read as covering the content of the minutes. `date`: the day ZOSPI entered into force (the eighth day after its publication in 2023). -/
def publish (date : Nat) : Norm SessionContent Handling :=
  { source := zospi "čl. 14 st. 1, st. 2 tač. e"
    enacted := date
    scope := fun d => d.recorded = true
    exceptions := [{ source := zospi "čl. 19", holds := fun d => d.restricted = true }]
    deontic := .duty fun _ c => c.resultsPublished = true ∧ c.debatePublished = true }

/-- ZCB čl. 15 st. 1 (quoted above). Condition: a debate of the Governing Board. The debate is not disclosed, and its results only if the Board so decides. In force from 20. 6. 1997 (the Bank's note). -/
def secrecy : Norm SessionContent Handling :=
  { source := other "čl. 15 st. 1"
    enacted := 19970620
    scope := fun d => d.boardDebate = true
    deontic := .duty fun _ c => c.debatePublished = false ∧ (c.resultsPublished = true → c.boardDecides = true) }

/-- A debate of the Governing Board recorded in its minutes; publication harms no protected interest. -/
def witness : SessionContent := ⟨true, true, false⟩

/-- As worded, the two collide there. -/
theorem collide (date : Nat) : Collide (publish date) secrecy witness := by
  refine ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, fun c h => ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h
  · exact Bool.noConfusion (h.1.2.symm.trans h.2.1)

/-- **The rejection**: the later law prevails, and the secrecy is not the narrower rule, since it also covers what was never recorded. -/
theorem settled {date : Nat} (hd : 19970620 < date) : Settled (publish date) secrecy := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [publish, secrecy, zospi, other], by decide, hd⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 { witness with recorded := false } rfl)
  | posterior => exact Nat.lt_asymm hd hp.2.2.2.2
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, publish, secrecy, zospi, other])
    · cases h
    · exact h
  | express => exact hp.elim id And.left

theorem not_genuine {date : Nat} (hd : 19970620 < date) : ¬ GenuineConflict (publish date) secrecy :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled hd)) h

/-! ## The other readings -/

/-- The duty to publish the conclusions alone. -/
def publishConclusions (date : Nat) : Norm SessionContent Handling :=
  { publish date with deontic := .duty fun _ c => c.resultsPublished = true }

/-- The Board decides to disclose the results, and the Bank publishes them without the debate: both are honoured. -/
theorem conclusions_do_not_collide (date : Nat) (d : SessionContent) : ¬ Collide (publishConclusions date) secrecy d :=
  fun h => h.2.2 ⟨true, true, false⟩ ⟨rfl, rfl, fun _ => rfl⟩

/-- The secrecy compared only among recorded debates (**not** the reading taken). -/
def secrecyOfRecords : Norm SessionContent Handling :=
  { secrecy with scope := fun d => d.boardDebate = true ∧ d.recorded = true }

theorem conflict_if_compared_by_records {date : Nat} (hd : 19970620 < date) : GenuineConflict (publish date) secrecyOfRecords := by
  have hc := collide date
  refine ⟨witness, ⟨hc.1, ⟨⟨rfl, rfl⟩, hc.2.1.2⟩, hc.2.2⟩, ?_⟩
  exact (unsettled_specialis_posterior (a := secrecyOfRecords) (b := publish date)
    ⟨rfl, rfl, fun _ h => h.2, { witness with boardDebate := false }, rfl, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by simp [publish, secrecyOfRecords, secrecy, zospi, other], by simp [secrecyOfRecords, secrecy], hd⟩).symm

end BihLaw.Findings.Bih2119
