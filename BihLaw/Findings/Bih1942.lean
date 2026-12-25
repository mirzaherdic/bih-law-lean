import BihLaw.Defeasible

/-!
# BIH-1942 (rejected): refugees, stateless persons and returned emigrants need no guarantee of citizenship (FBiH citizenship rulebook čl. 40 st. 1 tač. b), and the law asks for one only as the state regulation does (FBiH Zakon o državljanstvu čl. 8 st. 1 tač. l)

Formalized in MH-1402. The candidate rested on tač. l staying a condition for these persons, because čl. 11 st. 1 and 12 st. 1 do not list it among
the conditions they lift. Tač. l reads: 'da ima važeću garanciju o sticanju državljanstva Bosne i Hercegovine i Federacije **u skladu sa
odgovarajućim propisom Bosne i Hercegovine**'. That regulation, not in the corpus when the candidate was recorded, is the state Pravilnik o izdavanju
garancije u postupku sticanja državljanstva Bosne i Hercegovine (Službeni glasnik BiH 7/14). Its čl. 5 st. 1:

'Stranac iz zemlje sa kojom BiH ima zaključen Ugovor o dvojnom državljanstvu i stranac koji je podnio zahtjev za sticanje državljanstva BiH u smislu
odredaba čl. 11a., 12. stav 1. i 13. Zakona, ne pribavlja garanciju …'

It cites the state law by its old numbers: čl. 11a is čl. 12 of the consolidated text 22/16 (stateless persons and refugees), čl. 12 st. 1 is čl. 13
st. 1 (returned emigrants and their descendants), the same persons as čl. 11 and čl. 12 st. 1 of the FBiH law. A guarantee is issued only to a
foreigner 'koji ima strano državljanstvo' and in the cases listed in its čl. 3 st. 1, which are not these.

So the law itself takes over the exemption, and the rulebook repeats it ('U skladu s odredbom člana 5. stav (1) Pravilnika o izdavanju garancije').
-/

namespace BihLaw.Findings.Bih1942

open BihLaw

/-- On which provision of the Zakon o državljanstvu Federacije the foreigner applies. -/
inductive Applicant where
  /-- čl. 8, from a country without a treaty on dual citizenship (that case, tač. a of the rulebook, is left out) -/
  | ordinary
  /-- čl. 11: a stateless person or refugee, or their minor child -/
  | statelessOrRefugee
  /-- čl. 12 st. 1: a returned emigrant or a descendant of the first or second generation -/
  | returnedEmigrant
  deriving DecidableEq, Repr

/-- How the request is granted. -/
structure Grant where
  withGuarantee : Bool
  deriving Repr

/-- Rulebook čl. 40 st. 1 tač. b: 'sljedeća lica su oslobođena obaveze pribavljanja garancije … stranac koji je podnio zahtjev za sticanje
državljanstva Bosne i Hercegovine po članu 12, članu 13. stav (1) i članu 15. Zakona o državljanstvu BiH, odnosno za sticanje državljanstva
Federacije po čl. 11. i 12. stav (1) Zakona.' Allowed: citizenship granted without a guarantee. -/
def noGuarantee : Norm Applicant Grant :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 40 st. 1 tač. b" }
    enacted := 20161029
    scope := fun a => a = .statelessOrRefugee ∨ a = .returnedEmigrant
    deontic := .permission fun _ g => g.withGuarantee = false }

/-- Čl. 8 st. 1 tač. l without its last words: every applicant whom čl. 11 and 12 st. 1 do not expressly free needs the guarantee, and they
free nobody from tač. l. The reading of the candidate, **not** taken. -/
def guaranteeAlways : Norm Applicant Grant :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 8 st. 1 tač. l" }
    enacted := 20160505
    scope := fun _ => True
    deontic := .duty fun _ g => g.withGuarantee = true }

/-- State rulebook čl. 5 st. 1 (quoted above), which tač. l takes over with 'u skladu sa odgovarajućim propisom Bosne i Hercegovine'. -/
def stateExemption : Exception Applicant :=
  { source :=
      { jurisdiction := .state, rank := .bylaw,
        act := "Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 7/14", article := "čl. 5 st. 1" }
    holds := fun a => a = .statelessOrRefugee ∨ a = .returnedEmigrant }

/-- Čl. 8 st. 1 tač. l as written: the guarantee in line with the state regulation. -/
def guarantee : Norm Applicant Grant :=
  { guaranteeAlways with exceptions := [stateExemption] }

/-- Wherever the rulebook frees an applicant, the state regulation to which the law refers has freed them already: the law asks for no
guarantee there, so there is nothing to collide with. -/
theorem not_conflict : ¬ GenuineConflict noGuarantee guarantee :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨stateExemption, List.mem_singleton.2 rfl, h.1.1.1⟩) h

/-- Control: the law still asks an ordinary applicant for the guarantee. -/
theorem ordinary_needs_guarantee : guarantee.applies .ordinary := by
  refine ⟨trivial, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  rintro (h | h) <;> cases h

/-- What the rejection rests on: with the reference to the state regulation struck out, the pair would be a genuine conflict. -/
theorem conflict_without_reference : GenuineConflict noGuarantee guaranteeAlways :=
  ⟨.statelessOrRefugee,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl trivial, ⟨false⟩, rfl,
      fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1942
