import BihLaw.Defeasible

/-!
# BIH-3523 (rejected): refusal of conditional release in Brčko District: neither appeal nor dispute (Zakon o izvršenju krivičnih sankcija čl. 46 st. 1), and the appeal of the procedure law (Zakon o upravnom postupku čl. 11 st. 1, 209 st. 2)

* Zakon o izvršenju krivičnih sankcija, pritvora i drugih mjera u Brčko distriktu BiH (31/11) čl. 46 st. 1: 'Protiv odluke Komisije iz člana 43 ovog zakona ne može se izjaviti žalba, niti
  pokrenuti upravni spor.' The Commission is that of čl. 40, which the warden's proposal of čl. 43 goes to.
* Zakon o upravnom postupku Brčko distrikta BiH (ZUP; 3/00 to 23/19) čl. 209 st. 2: 'Žalba je dozvoljena protiv svake prvostepene odluke kada je zakonom isključena mogućnost upravnog
  spora.' Čl. 11 st. 1: 'Stranka ima pravo žalbe protiv prvostepenog rješenja Apelacionoj komisiji. Samo zakonom može se propisati da u pojedinim upravnim stvarima žalba nije
  dopuštena, i to ako se na drugi način obezbijedi zaštita prava i zakonitosti.'
* ZUP čl. 2: a special law may regulate single questions of procedure differently, 's tim da ne mogu biti suprotna načelima ovog zakona'.

Rejected in MH-2431. Assumed for the candidate: conditional release is an administrative matter (čl. 1a), the Commission's decision a first-instance ruling, and the prisoner has no other
protection. Unlike the FBiH law (BIH-1859), this ZUP has a body for every appeal, the Appeals Commission.

**The sanctions law is the special and the later one, and prevails** (`settled_209`, `settled_11`). It was adopted on 12. 10. 2011; ZUP čl. 2, 11 and 209 st. 2 have stood since 3/00,
in force 5. 9. 2000 (original and amending laws read in MH-2431). The consolidated text 48/11 enacts nothing.

**ZUP čl. 2 does not protect the principles against a later law.** It tells whoever makes a special law how to make it, and so does the second sentence of čl. 11 st. 1. Both are laws of the same
rank: no law binds a later one of its rank, and no clause of the Statute that was read gives the ZUP a higher one. The ZUP itself has moved the same way: čl. 208 st. 1, as 21/18 wrote it (in force
2. 6. 2018), gives the appeal only 'ako ovim ili posebnim zakonom nije propisano da žalba nije dopuštena', with no condition on other protection, so for this ruling it gives none
(`art208_gives_way`). And čl. 209 st. 2 is not among the principles (part I, chapter I), so čl. 2 would not reach it anyway. This is an inference; `conflict_if_principles_bind`
proves the other reading of čl. 2, on which čl. 11 would hold against the later law.

Whether the prisoner has enough protection (a new request after a year, čl. 46 st. 2; a request for protection of rights, disputes law čl. 38) is a question of the Statute and the Constitution, not
of these two laws.
-/

namespace BihLaw.Findings.Bih3523

open BihLaw

/-- A first-instance ruling in an administrative matter. -/
structure FirstRuling where
  /-- of the Commission, on conditional release -/
  conditionalRelease : Bool
  /-- another provision of a law excludes the administrative dispute -/
  excludedElsewhere : Bool
  deriving Repr

inductive Step where
  | appeals
  | accepts
  deriving DecidableEq, Repr

/-- A law excludes the dispute; for conditional release čl. 46 st. 1 itself does. -/
def disputeExcluded (s : FirstRuling) : Prop := s.conditionalRelease = true ∨ s.excludedElsewhere = true

/-- Sanctions law čl. 46 st. 1 (quoted above). `enacted` is the day of adoption: the day of publication is not on the Assembly's file; entry into force is later still, and only the
order counts. -/
def noAppeal : Norm FirstRuling Step :=
  { source :=
      { jurisdiction := .brcko, rank := .law,
        act := "Zakon o izvršenju krivičnih sankcija, pritvora i drugih mjera u Brčko distriktu Bosne i Hercegovine",
        gazette := "Službeni glasnik Brčko distrikta BiH 31/11", article := "čl. 46 st. 1" }
    enacted := 20111012
    scope := fun s => s.conditionalRelease = true
    deontic := .duty fun _ c => c ≠ .appeals }

def zup (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- ZUP čl. 209 st. 2 (quoted above): an appeal against every first-instance decision for which a law excludes the dispute. -/
def appealIfNoDispute : Norm FirstRuling Step :=
  { source := zup "čl. 209 st. 2"
    enacted := 20000905
    scope := disputeExcluded
    deontic := .permission fun _ c => c = .appeals }

/-- ZUP čl. 11 st. 1 (quoted above): the right of appeal against every first-instance ruling. Its second sentence lets a law exclude the appeal if rights are protected otherwise; here
they are taken not to be. `binds`: whether čl. 2 protects this principle against special laws, also later ones. -/
def rightOfAppeal (binds : Bool) : Norm FirstRuling Step :=
  { source := zup "čl. 11 st. 1"
    enacted := 20000905
    scope := fun _ => True
    overrides := fun _ => binds = true
    deontic := .permission fun _ c => c = .appeals }

theorem specific_209 : MoreSpecific noAppeal appealIfNoDispute :=
  ⟨fun _ h => Or.inl h, ⟨false, true⟩, Or.inr rfl, fun h => Bool.noConfusion h⟩

theorem specific_11 (binds : Bool) : MoreSpecific noAppeal (rightOfAppeal binds) :=
  ⟨fun _ _ => trivial, ⟨false, true⟩, trivial, fun h => Bool.noConfusion h⟩

/-- The literal collision with čl. 209 st. 2, for every ruling on conditional release. -/
theorem collide_209 (s : FirstRuling) (h : s.conditionalRelease = true) : Collide noAppeal appealIfNoDispute s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl (Or.inl h), .appeals, rfl, fun h => h rfl⟩

/-- **The sanctions law prevails over ZUP čl. 209 st. 2**: special and later. -/
theorem settled_209 : Settled noAppeal appealIfNoDispute := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, specific_209⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨h, hn⟩ => hn (specific_209.1 t h)
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20111012 < 20000905 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, noAppeal, appealIfNoDispute, zup])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- **It prevails over ZUP čl. 11 st. 1 too**, since čl. 2 does not bind a later law. -/
theorem settled_11 : Settled noAppeal (rightOfAppeal false) := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, specific_11 false⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨_, h⟩ => h trivial
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20111012 < 20000905 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, noAppeal, rightOfAppeal, zup])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact Bool.noConfusion h.1

/-- **BIH-3523 is no genuine conflict**, with either provision of the procedure law. -/
theorem not_genuine : ¬ GenuineConflict noAppeal appealIfNoDispute ∧ ¬ GenuineConflict noAppeal (rightOfAppeal false) :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_209) h, fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_11) h⟩

/-- 'ako ovim ili posebnim zakonom nije propisano da žalba nije dopuštena' (ZUP čl. 208 st. 1). -/
def specialLawExcludes : Exception FirstRuling := { source := zup "čl. 208 st. 1", holds := noAppeal.scope }

/-- ZUP čl. 208 st. 1 as 21/18 wrote it: the right of appeal, unless this or a special law excludes it. -/
def art208 : Norm FirstRuling Step :=
  { source := zup "čl. 208 st. 1"
    enacted := 20180602
    scope := fun _ => True
    exceptions := [specialLawExcludes]
    deontic := .permission fun _ c => c = .appeals }

/-- Though later, čl. 208 st. 1 gives no appeal here: it leaves the exclusion to the special law. -/
theorem art208_gives_way (s : FirstRuling) : ¬ Collide noAppeal art208 s :=
  fun h => not_collide_of_defeated_right ⟨specialLawExcludes, List.mem_singleton.2 rfl, h.1.1⟩ h

/-- The reading not taken: ZUP čl. 2 protects čl. 11 against later laws as well. Then the pair is open. -/
theorem conflict_if_principles_bind : GenuineConflict noAppeal (rightOfAppeal true) :=
  ⟨⟨true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, .appeals, rfl, fun h => h rfl⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩),
    fun h => h.2 .specialis ⟨rfl, rfl, specific_11 true⟩⟩

end BihLaw.Findings.Bih3523
