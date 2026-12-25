import BihLaw.Defeasible

/-!
# BIH-1345, cross-check (MH-1339)

Second formalization, written without reading `BihLaw.Findings.Bih1345` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1339 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj/`
(the cantonal law, ŽZH) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The texts.** ŽZH čl. 22 st. (1): "Tijelo državne službe može sporazumno s drugim tijelom državne službe u Županiji, uz suglasnost ili pismeni
zahtjev namještenika, preuzeti namještenika na poziciju koja je odgovarajuća poziciji s koje se vrši preuzimanje." St. (3): "Preuzimanje
se vrši pismenim sporazumom tijela državne službe." FBiH čl. 21 st. 1: "Popuna upražnjenog radnog mjesta u organu državne službe prvo
se vrši putem preuzimanja namještenika iz drugog organa državne službe o čemu se objavljuje interni oglas." Čl. 74 st. 1 tač. 5) fines the head
who fills the post by such a take-over "bez objavljivanja internog oglasa (član 21.)".

**Does ŽZH čl. 22 itself need an advertisement?** Čl. 21 st. (1) fills vacant posts by an internal competition, and čl. 57 e) fines a take-over
"bez objavljivanja internog natječaja (članak 21.)". Čl. 22 lists its own conditions and names no competition, and a competition open to
all employees in the canton has no place in an agreement about one employee. The rejected finding BIH-1300 settled the
pair čl. 22 / čl. 57 e) so on both readings of the latter: the permission stands. `no_clash_if_advertised` shows what follows from the
opposite reading.

**Outside the federal duty.** A transfer inside the body comes before (FBiH čl. 19), so it is another way of filling. FBiH čl. 27 applies to employees
the provisions of the Zakon o državnoj službi on 'eksterni premještaj'. Those are its čl. 35a (transfers that follow competences moving to
the institutions of BiH), so titled. Its čl. 22b, an agreed take-over without an advertisement, was added later (8/06), has the title
'Sporazumno preuzimanje …' and is not named by čl. 27; the federal employees law kept čl. 74 st. 1 tač. 5). The transfer of čl. 35a is an exception.

**Added after the comparison.** The blind version (commit d6113ec13) left out FBiH čl. 39 st. 3 tač. 2: a redundant employee is moved to a vacant
post in another body, with no advertisement. It is now the second exception (`redundant`); the witness and the rest are unchanged.

**Priority.** The norms belong to two legal orders, so *specialis* and *posterior* do not order them, and neither law has a clause
giving way to the other: FBiH čl. 79 orders the cantons to repeal their own laws on the employment of employees, ŽZH čl. 62 says
that the federal law stops applying on the canton's territory.
-/

namespace BihLaw.Findings.Bih1345CrossCheck

open BihLaw

/-- A body of the civil service, by where it belongs. -/
inductive Body where
  /-- a body of Županija Zapadnohercegovačka, or of a city or municipality in it (ŽZH čl. 1) -/
  | zzh
  /-- another administrative body in the Federation (FBiH čl. 1) -/
  | elsewhereInFederation
  deriving DecidableEq, Repr

/-- A post to be filled and the employee another body would give up for it. -/
structure Situation where
  /-- the body with the post -/
  receiving : Body
  /-- the body the employee works in, a different one -/
  giving : Body
  /-- the post is one of an employee (namještenik) and is vacant -/
  vacantEmployeePost : Bool
  /-- the employee agrees or has asked for it in writing -/
  consent : Bool
  /-- the post corresponds to the one the employee holds -/
  correspondingPost : Bool
  /-- a transfer under the rules on 'eksterni premještaj' -/
  externalTransfer : Bool
  /-- the employee was declared redundant in the giving body -/
  redundant : Bool
  deriving DecidableEq, Repr

/-- How the post is filled. -/
inductive Way where
  | transferInsideBody
  | takeOver
  | publicAdvertisement
  deriving DecidableEq, Repr

structure Filling where
  way : Way
  /-- an internal advertisement was published for the post -/
  internalAdvertisement : Bool
  /-- the two bodies agreed in writing -/
  writtenAgreement : Bool
  deriving DecidableEq, Repr

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- ŽZH čl. 22 st. (1) and (3): another body in the canton, the employee's consent or written request, a corresponding post; done by a written
agreement of the bodies. No competition is among the conditions. -/
def takeOverByAgreement : Norm Situation Filling where
  source := zzh "čl. 22 st. 1, 3"
  enacted := 20130801
  scope s := s.receiving = .zzh ∧ s.giving = .zzh ∧ s.vacantEmployeePost = true ∧ s.consent = true ∧ s.correspondingPost = true
  deontic := .permission fun _ c => c.way = .takeOver ∧ c.writtenAgreement = true

/-- FBiH čl. 21 st. 1 and čl. 74 st. 1 tač. 5), with čl. 1 and 23 st. 1: any vacant post of an employee in a body in the Federation. A take-over is
advertised internally, and the public advertisement comes only after that. -/
def internalAdvertisementFirst : Norm Situation Filling where
  source := fbih "čl. 21 st. 1, čl. 74 st. 1 tač. 5"
  enacted := 20050816
  scope s := s.vacantEmployeePost = true
  exceptions :=
    [{ source := fbih "čl. 27", holds := fun s => s.externalTransfer = true },
     { source := fbih "čl. 39 st. 3 tač. 2", holds := fun s => s.redundant = true }]
  deontic := .duty fun _ c => c.way = .transferInsideBody ∨ c.internalAdvertisement = true

/-- Every take-over under ŽZH čl. 22 st. (1) is a case, but an external transfer or that of a redundant employee. -/
theorem conflict_at (s : Situation) (h : takeOverByAgreement.scope s) (he : s.externalTransfer = false)
    (hr : s.redundant = false) :
    GenuineConflictAt takeOverByAgreement internalAdvertisementFirst s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, ⟨h.2.2.1, ?_⟩,
      ⟨⟨.takeOver, false, true⟩, ⟨rfl, rfl⟩, by simp [internalAdvertisementFirst]⟩⟩,
    unsettled_of_order_ne (by simp [takeOverByAgreement, internalAdvertisementFirst, zzh, fbih]) (fun h => h) (fun h => h)⟩
  intro e hm
  simp only [internalAdvertisementFirst, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl <;> simp [he, hr]

/-- A vacant clerk's post in a cantonal ministry, and a clerk of a municipality in the canton on a corresponding post who agrees. -/
def witness : Situation :=
  { receiving := .zzh, giving := .zzh, vacantEmployeePost := true, consent := true, correspondingPost := true, externalTransfer := false,
    redundant := false }

/-- The cantonal law lets the ministry take the clerk over by a written agreement with the municipality; the federal law forbids
filling the post so before an internal advertisement is published, and fines the head of the body. -/
theorem conflict : GenuineConflict takeOverByAgreement internalAdvertisementFirst :=
  ⟨witness, conflict_at witness (by simp [takeOverByAgreement, witness]) rfl rfl⟩

/-- Control: a take-over by agreement that was also advertised internally breaches neither. Were ŽZH čl. 22 read as allowing only
such take-overs, there would be no conflict. -/
theorem no_clash_if_advertised (s : Situation) (c : Filling) (h : c.internalAdvertisement = true) :
    ∀ f, internalAdvertisementFirst.deontic = .duty f → f s c := by
  intro f hf
  cases hf
  exact Or.inr h

end BihLaw.Findings.Bih1345CrossCheck
