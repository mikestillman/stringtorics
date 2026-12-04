newPackage(
        "StringTorics",
        Version => "0.8", -- bumped on 18 April 2025
        Date => "18 April 2025",
        Authors => {
            {Name => "Mike Stillman", 
            Email => "mike@math.cornell.edu", 
            HomePage => "http://pi.math.cornell.edu/~mike"}
        },
        Headline => "toric variety functions for string theory",
        DebuggingMode => true,
        AuxiliaryFiles => true,
        Configuration => { "computeGV" => "~/src/M2-workshops/Workshop-2024-Utah/ComputeGV/computeGV" },
        PackageExports => {
            "FourTiTwo", -- where is this used?
            "SimplicialComplexes",
            "NormalToricVarieties",
            "Schubert2",
            "Polyhedra",
            "ReflexivePolytopesDB",
            "CohomCalg",
            "Topcom",
            "Triangulations",
            "InverseSystems",
            "IntegerEquivalences",
            "PALPInterface"
            },
        PackageImports => {
            "LLLBases"
            }
        )

-- This branch (stringtorics-26.12) uses Triangulations 0.7 or later: the development version
-- (an M2 worktree; a PR to M2 is planned), not the one in M2 1.26.11 (0.6).
-- To use it before it is in an M2 release: installPackage("Triangulations", FileName => ...).
-- Branch main works with the released Triangulations.
needsTriangulationsVersion := "0.7"
if (
    v := apply(separate("\\.", (options Triangulations).Version), value);
    w := apply(separate("\\.", needsTriangulationsVersion), value);
    (v ? w) === symbol <
    ) then error("StringTorics: needs Triangulations version ", needsTriangulationsVersion,
    " or later, but version ", (options Triangulations).Version, " is loaded, from ",
    Triangulations#"source file", ".  Install the development version, or use the main branch of StringTorics")

export {
    -- Types defined here
    "ReflexivePolytope",
    "CYPolytope", -- rename to CYReflexivePair?  How about CYPolytope?
    "CalabiYauInToric",
    "CYToolsCY3", -- we should have a superclass for CalabiYauInToric, CYToolsCY3
    "TopologicalDataOfCY3",
    "GVTable",
    "GVRayTable",
    "CY3",

    ---------------------------------------------------------------------------
    -- polyhedral and cone utilities (avoiding slower routines in Polyhedra. --
    -- These will likely move to another package). ----------------------------
    ---------------------------------------------------------------------------
    "boundedLatticePoints",
    "latticePointsNormaliz",
    "coneInteriorLatticePoint",
    -- options for (some of) these
    "Bound",
    "NodeLimit",
    
    -- ReflexivePolytope
    "reflexivePolytope",
    "reflexive" => "reflexivePolytope", -- TODO: a synonym, or just the same behavior?
    "computeBasics",
    "CachedData",
    
    -- CYPolytope, CalabiYauInToric
    "InteriorFacets",
    "ID",
    "cyPolytope",
    "dump",
    "label",
    "findTwoFaceInteriorDivisors",
    "faceDimensions",
    "faceDimension",
    
    "cyData",
    "makeCY",
    "makeCYs",
    "calabiYau", -- versions might include:
       -- calabiYau(CYPolytope, Triangulation, Ring => RZ, Label => (a,i))
       -- The following are all taking the CY3 from a database:
       -- all take Ring as optional argument.
       -- calabiYau(String, CYPolytope, Label) -- from database, given Q
       -- calabiYau(String, Label) -- from database, uses Q from same database.
       -- calabiYau(String, Function, Label) -- from database, uses Q from same database.
       -- calabiYau(Database, CYPolytope, Label) -- from database, given Q.
       -- calabiYau(Database, Label) -- from database, uses Q from same database.
       -- calabiYau(Database, Function, Label) -- takes Q from Function, label.
       
    "basisIndices",
    "restrictTriangulation", -- restrict triangulation to each 2-face
    "picardRing",

    "isFavorable",

    -- Extra polyhedral facilities, for lattice points and faces of a Polyhedron
    -- how much of this shoiuld be exported??
    "vertexMatrix",
    "vertexList",
    "faceDimensionHash",
    "faceList",
    "dualFace",
    "minimalFace",
    "latticePointList",
    "latticePointHash",
    "interiorLatticePointList",
    "annotatedFaces",
    "latticePointsAndDimensions",
    "automorphisms",
    "automorphismsAsPermutations",
    "automorphismGroupGenerators",
    "automorphismGroupOrder",

    -- current triangulation code for ReflexivePolytope type...
    "isTriangulationOfPolytope",
    "findAllSimplicialFans",
    "findOneFRST",
    "findAllFRSTs", -- fine regular, point triangulations
    "findAllFRVTs", -- fine regular, but NOT point triangulations. This often crashes using topcom...
    -- finding one triangulation
    -- using opt level code to investigate nearby triangulations
    "partitionFRSTsByDFaceEquivalence",
    "findAllCYs",
    "findAllConnectedStarFine", -- ??
    "findStarFineGraph", -- ??


    -*
    A --> reflexivePolytope
    A --> triangulation T (of fan?  of point set?)
    A --> all, or many, triangulations Ts

    T --> CalabiYauInToric
    (Q,T) --> normal toric variety.
    T --> normal toric variety

    partition triangulations via 2-face equiv.
    is a T coming from a star triangulation of the polytope?
    A --> one point config triangulation (fine, regular),
          one FRST (but as fan, i.e. without the origin cone point
    (A,tri) (fan triangulation) --> toric variety, or calabiYauInToric
    A --> all triangulations (how to get all FRST's?)
    T --> generate all from that
    T --> toric variety
      --> calabiYauInToric
    *-

    
    -- older triangulation code (still useful?) 
    "Origin",
    "pointConfiguration",
    "regularStarTriangulation",
    "reflexiveToSimplicialToricVariety",
    "reflexiveToSimplicialToricVarietyCleanDegrees",
    "allZeros",
    "augmentWithOrigin",
    
    -- This set maybe should be included in NormalToricVarieties?
    "singularCones",
    "singularLocusInToric",
    "normalToricVarietyFromGLSM",

    -- IntersectionNumbers
    "intersectionNumbers",
    "toricIntersectionNumbers",
    "c2",
    "intersectionForm",
    "cubicForm",
    "c2Form",
    "intersectionNumbersOfCY", -- possibly not for export

    -- Cones of curves
    "toricMoriCone",
    "toricMoriConeCap",
        
    -- gvInvariants. Which do we really want to keep here?
    -- new code,  Rest will be removed?
    "gvInvariants",
    "gvRayTable",
    "gvCone",
    "extremalCurves",
    "displayRays",
    "moriCone",
    "degreeLimit", -- helper function to get the stored degree limit
    "nilpotentCurves",
    "GVs", -- field in GVTable hash table
    "partitionGVConeByGV",

    "MoriConeCap",

    -- the below code for GV invariants will be removed?
    -- this code is only now used in CYTools.m2
    "gvInvariantsAndCone",

-*    
    "classifyExtremalCurves",
    "extremalRayGVs",
    "gvByRay", -- should this be private?
    "gvRays",
    "gvRay",
*-    
    "gvTable",
    "isNilpotent",

    -- CY3: flopping via curves
    "makeCY3",
    "negatedCurves",
    "performFlop",

-*    
    -- remove these gvInvariant functions?
    "classifyExtremalCurve",

    "findLinearMaps",
*-

    -- Invariants
    "hubschInvariants",
    "PointCounter",
    "pointCounter",
    "pointCounts",
    "invariantsH11H12",
    "invariantContents",
    "hessianInvariants",
    "singularContents",
    "cubicConductorInvariants", -- rename?
    "cubicLinearConductorInvariants", -- rename?
    "singularContentsQuartic", -- rename?
    "aronhold",
    
    -- Topology
    "topologicalData",
    "isEquivalent",
    "invariants",
    "mapIsIsomorphism",
    "partitionByTopology",

    -- TopologySet's -- for determining equivalence
    "TopologySet",
    "topologySet",
    "representatives",
    "equivalences",
    "IgnoreSingles",
    "separateIfDifferent",
    "Defer",
        
    -- CompleteIntersectionInToric's
    "completeIntersection",
    "CompleteIntersectionInToric",
        "Ambient",
        "CI",
        "Equations",
    "equations",
    "LineBundle",
    "lineBundle",
    "LinearForm",
    "Basis",
    
    -- Creating databases of polytopes (with precomputed data).
    --"hodgeNumbers", -- of KSEntry: gives (h11, h12) from KSEntry.  Should be in ReflexivePolytopesDB? Now defined in PALPInterface
    "createCYDatabaseFiles",
    "combineCYDatabaseFiles",

    "addToCYDatabase",
    "readCYDatabase",
    "readCYs",
    "readCYPolytopes",
    "combineCYDatabases",
    "processCYPolytopes",

    -- Cohomology
    "toricCohomologySetup",
    "cohomologyBasis",
    "CohomologySetup",
    "cohomologyMatrix",
    "cohomologyMatrixRank",
    "genericCohomologyMatrix",
    
    -- new attempt at faster cohomology of line bundles in toric varieties.
    -- want the Laurent monomials.
    "toricOrthants",
    "H1orthants",
    "normalDegrees",
    "normalDegree",
    "setOfColumns",
    "getFraction",
    "findTope",
    "cohomologyFractions",
    
    -- cohomology for complete intersections in torics
    --TODO clean up this interface!
    "cohomologyVector",  -- currently calls CohomCalg, but shouold take an optional argument?
    "cohomologyFromLES",
    "collectLineBundles",
    "cohomologyOmega1",
    "removeUnusedVariables",
    "example0912'3524",
    "exampleP111122'44",
    "cohom",
    "nextBundle",
    "basicCohomologies",
    "hodgeDiamond",
    "hodgeVector",
    
    -- CY hypersurface cohomology info from polyhedral information
    "subcomplex",
    "complexWithInteriorFacesRemoved",
    -- The following are the ones we care about
    "hodgeCY", -- debugging only?
    "hodgeOfCYToricDivisor",
    "hodgeOfCYToricDivisors",
    "h11OfCY",
    "h21OfCY",

    
    -- new formula
    "hodgeVectorViaTheorem", -- TODO: is likely not correct currently.
    "tentativeHodgeVector", -- deprecated
    
    -- Topology of a CY3-fold.
    -- input: reflexive poytope, and triangulation.
    -- Some functions to have here:
    -- type: CY3ToricHypersurface.
    -- h11 X
    -- h12, h21 X
    -- intersectionNumbers X
    -- topology X (returns an object of TopologicalDataOfCY3)
    
    -- Gopakumar-Vafa invariants
    -- computed using Andres' computeGV code in C++
    
    -- Flop chains, Mori cones

    "BasisIndices",
    "IntersectionNumbers",
    "MoriHilbertGens",
    "Automorphisms",
    "FilePrefix",
    "Executable",
    "Mori",
    "Count",
    "Hodge",
    "NTFE",
    "PicardRing",
    "GVRays",
--    "h11",
--    "h12",
    "Label",
    "NegatedCurves"
    }

--- kludge to access parts of the 'Core'
hasAttribute = value Core#"private dictionary"#"hasAttribute";
getAttribute = value Core#"private dictionary"#"getAttribute";
ReverseDictionary = value Core#"private dictionary"#"ReverseDictionary";

-- The following is to access currently private engine routines
-- The code is in MyPolyhedra.m2 (currently).
protect Bound
protect NodeLimit
importFrom_"Core" { "rawGVInvariants", "raw",
    "rawLatticePoints", "rawLatticePointsNormaliz",
    "rawConeInteriorPoint", "rawFourierMotzkin",
    "checkHeft", "zeroTorsion", "isListOfListsOfIntegers" -- for findHeft in MyPolyhedra.m2
    }

------------------------------------
-- New types -----------------------
------------------------------------

TopologicalDataOfCY3 = new Type of List
  -- contains c2, cubic intersection form, h11, h12

  
CYPolytope = new Type of HashTable
CalabiYauInToric = new Type of HashTable
CY3 = new Type of HashTable 
CompleteIntersectionInToric = new Type of HashTable
CYToolsCY3 = new Type of HashTable

LineBundle = new Type of HashTable

lineBundle = method()
equations = method()

dump = method(Options => true)
isFavorable = method();
h11OfCY = method() -- deprecate this
h21OfCY = method() -- deprecate this
findAllFRSTs = method()

-- Utility function
dotProduct = method()
dotProduct(List, List) := (v,w) -> (
    if #v =!= #w then error "expected vectors of the same length";
    sum for i from 0 to #v-1 list v#i * w#i
    )

findEquivalence(CalabiYauInToric, CalabiYauInToric) := (X1, X2) -> (
    findEquivalence({c2Form X1, cubicForm X1}, {c2Form X2, cubicForm X2})
    )

load (currentFileDirectory | "StringTorics/MyPolyhedra.m2")
load (currentFileDirectory | "StringTorics/FaceData.m2") -- face data of reflexive polytopes, used by ReflexivePolytopes.m2
load (currentFileDirectory | "StringTorics/ReflexivePolytopes.m2")
load (currentFileDirectory | "StringTorics/CYPolytopeNew.m2")
load (currentFileDirectory | "StringTorics/CalabiYauInToric.m2")
load (currentFileDirectory | "StringTorics/IntersectionNumbers.m2")
load (currentFileDirectory | "StringTorics/GVInvariants.m2")
load (currentFileDirectory | "StringTorics/Invariants.m2")
load (currentFileDirectory | "StringTorics/Topology.m2")
load (currentFileDirectory | "StringTorics/ToricCompleteIntersections.m2") -- has some util code, but not much.  TODO: clean that up.
load (currentFileDirectory | "StringTorics/DatabaseCreation.m2")
load (currentFileDirectory | "StringTorics/Extras.m2")

protect nextVar
protect nextFinalVar
---------------------------------------------------
singularLocusInToric = method()
singularLocusInToric(Ideal, Ideal) := (I, B) -> (
    -- I: an ideal in the Cox ring, where B is the irrelevant ideal.
    -- return: a list of (codim Sing locus, groebner basis) for each max cone
    -- TODO: this I think only works in the smooth case so far.  FIX THIS.
    -- find singular locus on each open set.
    c := codim I;
    Is := for b in B_* list (
      sub(I, for x in support b list x => 1)
      );
    for J in Is list (
        singJ := J + minors(c, jacobian J);
        (codim singJ, gens gb singJ)
        )
    )

---------------------------------------------------

allzeros0 = (F, topvar, pt, lo, hi) -> (
  -- F is a polynomial in a poly ring (e.g. QQ[a,b,c])
  -- topvar
  if topvar == -1 then (return if F == 0 then {pt} else {});
  R := ring F;
  flatten for v from lo to hi list (
      G := sub(F, R_topvar => v);
      pt1 := prepend(v, pt);
      allzeros0(G, topvar-1, pt1, lo, hi)
      )
  )
allzeros1 = (F, topvar, pt, lo, hi, f) -> (
  -- F is a polynomial in a poly ring (e.g. QQ[a,b,c])
  -- topvar
  if topvar == -1 then (if F == 0 then f pt; return null);
  R := ring F;
  for v from lo to hi do (
      G := sub(F, R_topvar => v);
      pt1 := prepend(v, pt);
      allzeros1(G, topvar-1, pt1, lo, hi, f)
      )
  )
allZeros = method()
allZeros(RingElement, Sequence) := (F, lohi) -> (
    (lo,hi) := lohi;
    allzeros0(F, numgens ring F - 1, {}, lo, hi)
    )
allZeros(RingElement, ZZ, Sequence) := (F, topvar, lohi) -> (
    (lo,hi) := lohi;
    allzeros0(F, topvar, {}, lo, hi)
    )
allZeros(RingElement, ZZ, Sequence, Function) := (F, topvar, lohi, f) -> (
    (lo,hi) := lohi;
    allzeros1(F, topvar, {}, lo, hi, f)
    )

reflexiveToSimplicialToricVariety = method(Options => {
        CoefficientRing => QQ, 
        Variable =>  getSymbol "x"
        })

reflexiveToSimplicialToricVariety Polyhedron := opts -> (P1) -> (
    -- P1 is a reflexive polytope in the M lattice.
    -- Creates a simplicial toric variety via a triangulation
    -- of the normal fan of P1, using all of lattice points of (polar P1).
    -- Returns: a normal toric variety, whch uses all
    -- lattice points in the triangulation.
    P2 := polar P1;
    (LP,tri) := regularStarTriangulation(dim P2-2,P2);
    normalToricVariety(LP,tri,opts)
    )

-- Subroutines for reflexiveToSimplicialToricVarietyCleanDegrees
-- These might be generally useful too?
  findFirstUnitVectors = method()
  findFirstUnitVectors Matrix := List => (M) -> (
      -- returns the indices of the the columns which are unit vectors,
      -- if there are two or more columns corresponding to the same unit vector, take the first.
      -- the result is in increasing list of integers.
      e := entries transpose M;
      unitposition := (col) -> if all(col, a -> a >= 0) and sum col === 1 then position(col, a -> a === 1) else null;
      H := partition(c -> unitposition e_c, toList(0..numcols M-1));
      ks := select(keys H, k -> k =!= null);
      sort for k in ks list min(H#k)
      )

  -- extend the nice unit vectors to a list p of n columns (n = numrows M)
  -- so that det M_p = 1 or -1.
  -- compute the inverse A of this n x n matrix.
  -- then compute A^-1 * M, and return this list of columns.
  -- TODO: don't use subsets...
  findInvertibleSubmatrix = method(Options => {Limit => 10000})
  findInvertibleSubmatrix(Matrix, List) := List => opts -> (M, p) -> (
      -- M is a matrix over the integers
      -- p is a list of column indices of M (indices run from 0 to numcols M - 1)
      -- Find a list q containing p (if possible), of column indices,
      --   s.t. det(M_q) = 1 or -1.
      -- Return q, or null, if one cannot be found.
      S := set toList(0..numcols M - 1);
      others := sort toList(S - set p);
      needed := numrows M - #p;
      if binomial(#others, needed) > opts.Limit then return null;
      -- really: do some random choices of q containing p.
      trythese := subsets(others, needed);
      tried := 0;
      for q1 in trythese do (
          q := join(q1,p);
          tried = tried+1;
          if abs det(M_q) == 1 then (
              if debugLevel >= 1 then (
                  << "found suitable set of columns after " << tried << " step" 
                  << if tried == 1 then "" else "s" << endl;
                  );
              return sort q;
              );
          );
      << "tried all determinants: none had unit determinant" << endl;
      null
      )

reflexiveToSimplicialToricVarietyCleanDegrees = method(Options => options reflexiveToSimplicialToricVariety)
reflexiveToSimplicialToricVarietyCleanDegrees Polyhedron := Sequence => opts -> (P1) -> (
    -- returns (V, q) where
    -- V is essentially reflexiveToSimplicialToricVariety P1
    --   except that the degrees of the ring have been cleaned up
    -- AND 
    -- a list of column indices (or of rays) in ascending order, 
    -- whose degrees form a basis, in fact the identity matrix.
    -- null is returned if no such q can be found, or the algorithm
    -- doesn't find it.
    -- Note: we don't really need ring V0 here...
    P2 := polar P1;
    (LP,tri) := regularStarTriangulation(dim P2-2,P2);
    D := transpose syz matrix transpose LP;
    print D;
    p := findFirstUnitVectors D;
    q := findInvertibleSubmatrix(D, p);
    if q === null then null
    else (
        A := D_q;
        D' := A^-1 * D;
        (normalToricVariety(LP, tri, WeilToClass => D', opts), q)
        )
    )

---------------------------------------
-- Code for toric varieties packages --
---------------------------------------

  singularCones = method()
  singularCones(ZZ, NormalToricVariety) := (coneDim, X) -> (
      rys := transpose matrix rays X;
      which := orbits(X, coneDim);
      select(which, f -> (
              I := trim minors(#f, rys_f);
              I != 1))
      )
  singularCones(ZZ, NormalToricVariety, Thing) := (coneDim, X, notused) -> (
      -- This version also returns the multiplicity, for non smooth cones.
      rys := transpose matrix rays X;
      which := orbits(X, coneDim);
      for f in which list (
          I := trim minors(#f, rys_f);
          if I == 1 then continue;
          f => I_0
          )
      )

  QQCartierCoefficients = method ()
  QQCartierCoefficients ToricDivisor := List => D -> (
    X := variety D;
    rayMatrix := QQ ** matrix rays X;
    coeffs := QQ ** transpose (matrix {entries D});
    apply (max X, sigma -> coeffs^sigma // rayMatrix^sigma)
    );

  monomialsToLatticePoints = method()
  monomialsToLatticePoints(ToricDivisor, List) := List => (D, monoms) -> (
      -- given a list of monomials in the Cox ring, returns their corresponding lattice point in the M lattice.
      -- Maybe we do not need D?  Just the toric variety itself?
    X := variety D;    
    if not isProjective X then 
        error "--expected the underlying toric variety to be projective";
    degs := QQ ** transpose matrix rays X;
    deginverse := transpose(id_(QQ^(numrows degs)) // degs);
    coeff := matrix vector D;
    for mon in monoms list (
        flatten entries sub(deginverse * (transpose matrix{first exponents mon} - coeff), ZZ)
	)
    )

  -- classMapFromGLSM(rayList, GLSM): the map from torus-invariant Weil divisors to the class
  -- group, in the form normalToricVariety expects for WeilToClass (target: prune cokernel
  -- matrix rayList, as NormalToricVarieties computes it), whose free part is GLSM.
  -- GLSM: an r x n integer matrix whose rows are a ZZ-basis of the relations among the n rays.
  -- If the class group is free, this is GLSM.  If it has torsion, the torsion rows are those of
  -- NormalToricVarieties' own map, and the free rows are GLSM.  This is again an isomorphism:
  -- the free rows of that map and GLSM are both onto ZZ^r with the same kernel (the
  -- saturation of the lattice spanned by the coordinate rows of the rays), so they differ by
  -- an element of GL_r(ZZ).
  classMapFromGLSM = method()
  classMapFromGLSM(List, Matrix) := Matrix => (rayList, GLSM) -> (
      clX := prune cokernel matrix rayList;
      P := presentation clX;
      torsionRows := select(numrows P, i -> P^{i} != 0);
      if #torsionRows == 0 then return GLSM;
      if numrows P - #torsionRows != numrows GLSM then
          error("classMapFromGLSM: expected a GLSM with ", numrows P - #torsionRows,
              " rows (the rank of the class group)");
      A0 := matrix (clX.cache.pruningMap)^(-1);
      k := -1;
      matrix for i from 0 to numrows P - 1 list (
          if member(i, torsionRows) then first entries A0^{i}
          else (k = k + 1; first entries GLSM^{k}))
      )

  -- normalToricVarietyFromGLSM(GLSM, maxCones): the rays are recovered as syz GLSM.  The GLSM
  -- only records the free part of the class group, so the result always has a free class
  -- group: if the toric variety the GLSM came from has torsion in its class group (its rays
  -- do not span the lattice), this is a different toric variety.  When the rays are known,
  -- use normalToricVariety(rays, maxCones, WeilToClass => classMapFromGLSM(rays, GLSM)).
  normalToricVarietyFromGLSM = method(Options=>options normalToricVariety)
  normalToricVarietyFromGLSM(Matrix, List) := opts -> (GLSM, maxCones) -> (
      -- create rays from GLSM degrees (which will then be the output of
      rays := entries syz GLSM;
      normalToricVariety(rays, maxCones, opts, WeilToClass => GLSM)
      )
  normalToricVarietyFromGLSM(Matrix, MonomialIdeal) := opts -> (GLSM, SRIdeal) -> (
      -- this switch to dual should be much simpler than this...
      n := numColumns GLSM; -- also should be the number of variables of the ring SRIdeal
      allvars := set toList(0..n-1);
      maxcones := (dual SRIdeal)_*/(f -> sort toList(allvars - (support f)/index//set));
      normalToricVarietyFromGLSM(GLSM, maxcones, opts)
      )

  -- This function isn't used anywhere??
  pointConfiguration = method(Options => {Homogenize=>false, Origin => false});
  pointConfiguration(ZZ,Polyhedron) := opts -> (maxdim, P2) -> (
      LP := select(latticePointList P2, lp -> dim(P2, minimalFace(P2, lp)) <= maxdim);
      A := transpose matrix LP;
      if opts.Origin then 
        A = A | matrix for i from 1 to numRows A list {0};
      if opts.Homogenize then
        A = A || matrix {for i from 1 to numColumns A list 0};
      A
      )

-- TODO: what should this be returning??  Probably a Triangulation object.
-- But with or without the cone vertex??
regularStarTriangulation = method()
regularStarTriangulation Polyhedron := (P2) -> (
    LP := drop(latticePointList P2, -1);
    A := transpose matrix LP;
    tri := max regularFineTriangulation A;
    -- Now, this is not a star triangulation...  But we think we can make it so in the
    -- following way.
    facetlist := (faceList(dim P2-1, P2))/(f -> latticePointList(P2,f));
    newtri := sort flatten for f in tri list (
        fac := select(facetlist, g -> #((set f) * (set g)) == dim P2);
        for g in fac list sort toList ((set f) * (set g))
        );
    (LP,newtri)
    )

regularStarTriangulation(ZZ,Polyhedron) := (maxdim, P2) -> (
    LP := select(latticePointList P2, lp -> dim(P2, minimalFace(P2, lp)) <= maxdim);
    A := transpose matrix LP;
    A = A | matrix for i from 1 to numRows A list {0};
    tri := topcomRegularFineTriangulation A;
    -- Now, this is not a star triangulation...  But we think we can make it so in the
    -- following way.
    H := latticePointHash P2;
    fullset := set for lp in LP list H#lp;
    facetlist := faceList(dim P2-1, P2);
    facetlist = facetlist/(f -> (
            sort toList(set latticePointList(P2,f) * fullset)
            ));
    newtri := sort flatten for f in tri list (
        fac := select(facetlist, g -> #((set f) * (set g)) == dim P2);
        for g in fac list sort toList ((set f) * (set g))
        );
    (LP,newtri)
    )


load (currentFileDirectory | "StringTorics/LineBundleCohomology.m2")

-----------------------
-- Examples -----------
-----------------------
example0912'3524 = () -> (value /// () -> (
    R := QQ[v1, v2, v3, v4, v5, v6, v1s, v7, v8, v9, v10];
    SR := {{v3,v9},{v5,v9},{v7,v10},{v1,v2,v3},
          {v4,v1s,v8},{v4,v7,v8},{v4,v8,v9},
          {v5,v6,v1s},{v5,v6,v10},{v1,v2,v6,v1s}};
    SR = monomialIdeal(SR/product);
    GLSM := transpose matrix {{3, 3, 3, 3, 0}, {2, 2, 2, 2, 0},
      {1, 0, 0, 0, 0}, {0, 0, 1, 0, 0}, {0, 0, 0, 1, 0},
      {0, 1, 0, 0, 0}, {0, 1, 1, 0, 0}, {0, 0, 1, 0, 1},
      {0, 0, 1, 0, 0}, {0,-1,-1, 1,-1}, {0, 0, 0, 0, 1}};
    normalToricVarietyFromGLSM(GLSM, SR)
    )
  ///
  )

exampleP11222'8 = () ->  (value /// () -> (
        -- P^4_{11222}[8]
        -- Actually: we desingularize the ZZ/2 - singularity of this
        rays := {{-1,-2,-2,-2}, 
                 {1,0,0,0},
                 {0,1,0,0},
                 {0,0,1,0},
                 {0,0,0,1},
                 {0,-1,-1,-1}};
        maxcones := {
            {0, 2, 3, 4}, 
            {0, 2, 3, 5}, 
            {0, 2, 4, 5}, 
            {0, 3, 4, 5}, 
            {1, 2, 3, 4}, 
            {1, 2, 3, 5}, 
            {1, 2, 4, 5}, 
            {1, 3, 4, 5}};
        GLSM := transpose matrix {
            {1,0}, {1,0}, {2,1}, {2,1}, {2,1}, {0,1}};
        normalToricVariety(rays, maxcones, WeilToClass => GLSM)
        )
    ///
    )

exampleP111122'44 = () -> (value /// () -> (
        rays := {{-1,-1,-1,-2,-2}, 
                 {1,0,0,0,0},
                 {0,1,0,0,0},
                 {0,0,1,0,0},
                 {0,0,0,1,0},
                 {0,0,0,0,1}};
        maxcones := {
            {0, 1, 2, 3, 4},
            {0, 1, 2, 3, 5},
            {0, 1, 2, 4, 5},
            {0, 1, 3, 4, 5},
            {0, 2, 3, 4, 5},
            {1, 2, 3, 4, 5}};
        GLSM := transpose matrix {
            {1}, {1}, {1}, {1}, {2}, {2}};
        normalToricVariety(rays, maxcones, WeilToClass => GLSM)
        )
    ///
    )

 findAllFRSTs NormalToricVariety := (V) -> findAllFRSTs transpose matrix rays V
 findAllFRSTs Matrix := List => (A) -> (
     A1 := A | map(target A, (ring source A)^1, 0);
     Ts := allTriangulations(A1, Fine => true, RegularOnly => true);
     if #Ts === 0 or #Ts#0 == 0 then (
         count := 0;
         while count < 10 and (#Ts === 0 or #Ts#0 == 0) do (
             Ts = allTriangulations(A1, Fine => true, RegularOnly => true);
             count = count + 1;
             );
         --if #Ts == 0 then error "no triangulation could be found";
         << "WARNING: TOPCOM failed to find triangulations, then found them after " << 
           count << " attempt(s)" << endl;
         );
     --<< "Ts = (before selection): " << netList Ts << endl;
     Ts1 := select(Ts, isStar);
     --<< "Ts1 = (after): " << netList Ts1 << endl;
     assert all(Ts1, tri -> all(max tri, s -> s#-1 == numcols A));
     result := Ts1/(t -> (entries transpose A, (max t)/(s -> drop(s, -1))));
     result/last -- get rid of the actual vertices, which should match columns of A
     )

-- findAllSimplicialFans A: all simplicial fans (triangulations of the vector
-- configuration given by the columns of A), as lists of maximal cones (lists of
-- column indices).  Fine => true: only those using every column.  RegularOnly =>
-- true: only the regular ones (for a complete fan: the projective ones).
--
-- TOPCOM enumerates all triangulations (ConnectedToRegular => false: the
-- flip-graph search from a regular triangulation sometimes returned nothing on
-- vector configurations).  Regularity is then tested with the engine LP
-- (isRegularTriangulation, Strategy => Engine).  This replaces
-- isProjective normalToricVariety, which was ~30 times slower and wrongly
-- rejects some projective fans (an integer-span test in its last line).
--
-- In the past TOPCOM occasionally returned no triangulations at all; a valid
-- configuration always has one, so we retry a few times, warning each time.
-- (Not observed in Dec 2026 tests: 400 repeated calls, always the same answer.)
findAllSimplicialFans = method(Options => {Fine => true, RegularOnly => true})
findAllSimplicialFans Matrix := List => opts -> (A) -> (
    callTopcom := () -> topcomAllTriangulations(A,
        Homogenize => false,
        RegularOnly => false,
        ConnectedToRegular => false,
        Fine => opts.Fine);
    maxAttempts := 5;
    Ts := callTopcom();
    attempt := 1;
    while (#Ts == 0 or #Ts#0 == 0) and attempt < maxAttempts do (
        attempt = attempt + 1;
        << "warning: findAllSimplicialFans: TOPCOM returned no triangulations; trying again (attempt "
           << attempt << " of " << maxAttempts << ")" << endl;
        Ts = callTopcom();
        );
    if #Ts == 0 or #Ts#0 == 0 then
        error("findAllSimplicialFans: TOPCOM returned no triangulations in " | maxAttempts | " attempts");
    if opts.RegularOnly then
        Ts = select(Ts, T -> isRegularTriangulation(A, T, Strategy => Engine));
    Ts
    )

----------------------------------------------------------------
-- FRST Triangulations (Fine, regular, star triangulations) ----
----------------------------------------------------------------
  
reflexiveToSimplicialToricVariety Polyhedron := opts -> (P1) -> (
    -- P1 is a reflexive polytope in the M lattice.
    -- Creates a simplicial toric variety via a triangulation
    -- of the normal fan of P1, using all of lattice points of (polar P1).
    -- Returns: a normal toric variety, whch uses all
    -- lattice points in the triangulation.
    P2 := polar P1;
    (LP,tri) := regularStarTriangulation(dim P2-2,P2);
    normalToricVariety(LP,tri,opts)
    )

topes400to491 = {
KSEntry "4 6  M:29 6 N:557 6 H:404,14 [780] id:0
    1    0    0    0  -33   -9
    0    1    0    0  -22   -6
    0    0    1    0   -9   -3
    0    0    0    1   -1    1",
KSEntry "4 6  M:26 6 N:560 6 H:404,14 [780] id:1
    1    0    0  -21    0  -33
    0    1    0  -14    0  -22
    0    0    1   -6    0   -9
    0    0    0    0    1   -1",
KSEntry "4 7  M:29 7 N:557 7 H:404,14 [780] id:2
    1    0    0    0  -33   -3  -39
    0    1    0    0  -22   -2  -26
    0    0    1    0   -9   -1  -11
    0    0    0    1   -1    1   -1",
KSEntry "4 7  M:28 7 N:558 7 H:404,14 [780] id:3
   1   0   0 -21   0 -33  -6
   0   1   0 -14   0 -22  -4
   0   0   1  -6   0  -9  -2
   0   0   0   0   1  -1   1",
KSEntry "4 7  M:27 7 N:559 7 H:404,14 [780] id:4
    1    0    0  -21    0  -33   -3
    0    1    0  -14    0  -22   -2
    0    0    1   -6    0   -9   -1
    0    0    0    0    1   -1    1",
KSEntry "4 8  M:28 8 N:558 8 H:404,14 [780] id:5
   1   0   0 -21   0 -33  -3 -36
   0   1   0 -14   0 -22  -2 -24
   0   0   1  -6   0  -9  -1 -10
   0   0   0   0   1  -1   1  -1",
KSEntry "4 6  M:26 6 N:576 6 H:416,14 [804] id:0
   1   0   0 -21   0 -35
   0   1   0 -14   0 -23
   0   0   1  -6   0 -10
   0   0   0   0   1  -1",
KSEntry "4 7  M:29 7 N:575 7 H:416,14 [804] id:1
    1    0    0    0  -35   -1   -7
    0    1    0    0  -23   -1   -5
    0    0    1    0  -10    0   -2
    0    0    0    1   -1    1    1",
KSEntry "4 6  M:28 6 N:598 6 H:433,13 [840] id:0
    1    0    0    0  -36   -6
    0    1    0    0  -24   -4
    0    0    1    0  -10   -2
    0    0    0    1   -1    1",
KSEntry "4 6  M:26 6 N:600 6 H:433,13 [840] id:1
    1    0    0  -21    0  -36
    0    1    0  -14    0  -24
    0    0    1   -6    0  -10
    0    0    0    0    1   -1",
KSEntry "4 7  M:28 7 N:598 7 H:433,13 [840] id:2
    1    0    0    0  -36   -3  -39
    0    1    0    0  -24   -2  -26
    0    0    1    0  -10   -1  -11
    0    0    0    1   -1    1   -1",
KSEntry "4 7  M:27 7 N:599 7 H:433,13 [840] id:3
   1   0   0 -21   0 -36  -3
   0   1   0 -14   0 -24  -2
   0   0   1  -6   0 -10  -1
   0   0   0   0   1  -1   1",
KSEntry "4 6  M:27 6 N:639 6 H:462,12 [900] id:0
    1    0    0    0  -39   -3
    0    1    0    0  -26   -2
    0    0    1    0  -11   -1
    0    0    0    1   -1    1",
KSEntry "4 6  M:26 6 N:640 6 H:462,12 [900] id:1
   1   0   0 -21   0 -39
   0   1   0 -14   0 -26
   0   0   1  -6   0 -11
   0   0   0   0   1  -1",
KSEntry "4 5  M:26 5 N:680 5 H:491,11 [960] id:0
    1    0    0    0  -42
    0    1    0    0  -28
    0    0    1    0  -12
    0    0    0    1   -1"
}

load (currentFileDirectory | "StringTorics/Flops.m2")

-- This file refers to many of the method names defined earlier, applied to CYToolsCY3
load (currentFileDirectory | "StringTorics/CYTools.m2")

beginDocumentation()

-- Problems
-- . how to determine favorable?
-- . which toric variety do we want?
-- . want a smooth one
-- . want to compute h^11(X) using cohomcalg, but
--   examples can be too big
-- . triangulations can be too big
-- . what else can be too big?

load (currentFileDirectory | "StringTorics/Doc.m2")
load (currentFileDirectory | "StringTorics/DocMyPolyhedra.m2")
load (currentFileDirectory | "StringTorics/DocCYPolytope.m2")
load (currentFileDirectory | "StringTorics/DocCalabiYauInToric.m2")
load (currentFileDirectory | "StringTorics/DocDatabases.m2")
load (currentFileDirectory | "StringTorics/DocCI.m2")
load (currentFileDirectory | "StringTorics/DocIntersectionNumbers.m2")
load (currentFileDirectory | "StringTorics/DocTopology.m2")
load (currentFileDirectory | "StringTorics/DocInvariants.m2")
load (currentFileDirectory | "StringTorics/DocLineBundleCohomology.m2")
load (currentFileDirectory | "StringTorics/DocGVInvariants.m2")
load (currentFileDirectory | "StringTorics/Test.m2")
load (currentFileDirectory | "StringTorics/TestCYPolytope.m2")
load (currentFileDirectory | "StringTorics/TestToricCIs.m2")
load (currentFileDirectory | "StringTorics/TestIntersectionNumbers.m2")
load (currentFileDirectory | "StringTorics/TestInvariants.m2")
load (currentFileDirectory | "StringTorics/TestTopology.m2")
load (currentFileDirectory | "StringTorics/TestMyPolyhedra.m2")
load (currentFileDirectory | "StringTorics/TestFaceData.m2")

end--

restart
  uninstallAllPackages()

restart
  -- all 4 packages install cleanly and check cleanly 15 June 2026.
  installPackage "IntegerEquivalences" 
  installPackage "DanilovKhovanskii" 
  installPackage "PALPInterface"
  elapsedTime installPackage "StringTorics"  -- 72 sec, 6/7/2026 
  
  check IntegerEquivalences -- 8 checks, finishes to completion, 1 takes 6.6 sec (now it takes 9.7 sec 4/30/2026)
  check "DanilovKhovanskii" -- 10 checks, finishes, 3 take some time (3.9sec, 4.9sec, 16.5 sec).
  check "PALPInterface"
  elapsedTime check "StringTorics" -- 78 sec, 6/7/2026
    -- currently: 48 tests, finishes to completion.  Longest tests: 9.2, 7.1, 5.9 sec
    -- works offline (so not accessing KS database).

restart
uninstallPackage "StringTorics"
restart
needsPackage "StringTorics"
restart
installPackage "StringTorics"
viewHelp oo
restart
check "StringTorics" 

-- Generation of some examples
L = kreuzerSkarke(20, Limit => 100, Access=>"wget")
L = kreuzerSkarke(15, Limit => 100)
L = kreuzerSkarke(13, Limit => 100)
L = kreuzerSkarke(10, Limit => 100)
A = matrix L_50
P = convexHull A
isReflexive P
X = reflexiveToSimplicialToricVariety P
  max X
  # rays X
  sr = dual monomialIdeal X
  for i from 0 to #L-1 list (
      elapsedTime X = reflexiveToSimplicialToricVariety convexHull matrix L_i;
      if # rays X > 64 then continue;
      elapsedTime S = try ring X else null;
      if S === null then continue;
      sr = elapsedTime dual monomialIdeal X;
      if numgens sr > 64 then continue;
      i
      )
  Xs = for i from 0 to #L-1 list (
      elapsedTime X = reflexiveToSimplicialToricVariety convexHull matrix L_i
      )

  tally apply(Xs, X -> # rays X)
  select(Xs, X -> elapsedTime try (ring X; true) else false) -- h11=13, h11=15: all ok here...
  tally apply(Xs, X -> numgens elapsedTime dual monomialIdeal X)
  tally apply(Xs, X -> # rays X)
  positions(Xs, X -> numgens elapsedTime dual monomialIdeal X < 64)
  max Xs_28
  debug CohomCalg
  print toCohomCalg Xs_28  -- h11 = 15
  
  -- h11 = 15:
  positions(Xs, X -> numgens elapsedTime dual monomialIdeal X == 39) -- h11=15 indices: 51, 66.
  max Xs_51      
  rays Xs_51
  print toCohomCalg Xs_51

  -- h11 = 15:
  positions(Xs, X -> numgens elapsedTime dual monomialIdeal X == 24) -- h11=10 indices: 6.
  max Xs_6
  rays Xs_6
  print toCohomCalg Xs_6
    

str = getKreuzerSkarke(4,100,Limit=>10)
time polytopes = parseKS str;
#polytopes
time for p in polytopes list (p_0, matrixFromString p_1);


str = getKreuzerSkarke(50,100,Limit=>4000);
str = getKreuzerSkarke(50,100,Limit=>0)
str = getKreuzerSkarke(4,4,Limit=>10)
str = getKreuzerSkarke(4,8,Limit=>10)
for i from 1 to 20 list parseKS getKreuzerSkarke(4,i,Limit=>10)
for i from 21 to 30 list parseKS getKreuzerSkarke(4,i,Limit=>10)
for i from 31 to 40 list parseKS getKreuzerSkarke(4,i,Limit=>10)
join oo
flatten oo
netList oo

-- Experiments for Batyrev formula
restart
needsPackage "StringTorics"
getKreuzerSkarke(3,57)
polytopes = parseKS oo;
netList polytopes
polystr = polytopes_2
A = matrixFromString polystr_1
P = convexHull A
P2 = polar P

-- Part 1:
# latticePoints(P2) == 8

-- Part2: facets of P2
faces1 = faces(1, P2)

F = faces1_0
vertices F
latticePoints F

for f in faces1 list ((# latticePoints f) - numColumns vertices F)
F = faces1_3
hyperplanes F
(first (hyperplanes F)) * vertices F
H = for f in faces(1,F) list hyperplanes f
latticePoints F
for p in oo list H_0_0 * p

-- Need a function: given a lattice point, and a polytope, is the point in the polytope?
  -- Is it on the boundary?
L = latticePoints F  
interiorLatticePoints F
for p in L list contains(F,p)
for f in faces(1,P2) list interiorLatticePoints f
for f in faces(2,P2) list interiorLatticePoints f
F22 = faces(2,P2)
first oo
polar oo
vertices oo

F2 = faces(2,P)
#F22
#F2
faces(4,P)
faces(1,P2)
# faces(2,P2)
# faces(3,P)
faces(3,P2)
faces(2,P)

-- Ben's code for morigenerators, translated into M2.
moriGenerators = method()
moriGenerators(List, List) := (rays, cones) -> (
    -- rays: a list of points in ZZ^n
    -- cones: a list of lists of size n, each element is a subset of 0..n-1,
    --   representing the simplicial cones of a fan with rays 'rays'
    n := #(rays#0);
    cones := cones/set;
    -- assert: all rays have length n, and all cones have n as well
    walls := select(subsets(n,2), x -> # toList (cones#(x_0) * cones#(x_1)) == n-1);
    commons := for x in walls list toList (cones#(x_0) + cones#(x_1));
    walls
    )
rays25 = {{2, -1, -1, -1}, {-1, 0, -1, -1}, {-1, 1, -1, -1}, {-1, 0, 
    4, -1}, {-1, 1, 0, -1}, {-1, 0, -1, 0}, {-1, 1, -1, 4}, {-1, 0, 4,
     0}, {-1, 1, 0, 4}, {-1, 1, 0, 3}, {-1, 1, -1, 3}, {-1, 1, 0, 
    2}, {-1, 1, -1, 2}, {-1, 1, 0, 1}, {-1, 1, -1, 1}, {-1, 1, 0, 
    0}, {-1, 1, -1, 0}, {0, 0, 1, 1}, {0, 0, 0, 1}, {0, 0, -1, 1}, {0,
     0, 1, 0}, {0, 0, -1, 0}, {0, 0, 1, -1}, {0, 0, 0, -1}, {0, 
    0, -1, -1}, {-1, 0, 3, 0}, {-1, 0, 2, 0}, {-1, 0, 1, 0}, {-1, 0, 
    0, 0}, {-1, 0, 3, -1}, {-1, 0, 2, -1}, {-1, 0, 1, -1}, {-1, 0, 
    0, -1}};
cones25 = {{0, 7, 9, 11}, {0, 6, 9, 11}, {6, 7, 9, 11}, {0, 4, 10, 
    12}, {0, 5, 10, 12}, {4, 5, 10, 12}, {0, 4, 7, 15}, {0, 4, 6, 
    15}, {4, 6, 7, 15}, {0, 2, 4, 16}, {0, 2, 5, 16}, {2, 4, 5, 
    16}, {6, 7, 8, 17}, {7, 8, 9, 17}, {6, 7, 8, 9}, {0, 6, 8, 
    17}, {0, 8, 9, 17}, {0, 6, 8, 9}, {0, 6, 7, 17}, {0, 7, 9, 
    17}, {0, 6, 7, 18}, {3, 4, 5, 6}, {5, 6, 10, 19}, {4, 5, 6, 
    10}, {5, 6, 18, 19}, {0, 4, 6, 10}, {0, 6, 10, 19}, {0, 6, 18, 
    19}, {0, 5, 10, 19}, {0, 5, 18, 19}, {7, 11, 13, 20}, {6, 7, 11, 
    13}, {7, 13, 15, 20}, {6, 7, 13, 15}, {0, 11, 13, 20}, {0, 6, 11, 
    13}, {0, 13, 15, 20}, {0, 6, 13, 15}, {0, 7, 11, 20}, {0, 7, 15, 
    20}, {5, 12, 14, 21}, {4, 5, 12, 14}, {5, 14, 16, 21}, {4, 5, 14, 
    16}, {0, 4, 12, 14}, {0, 12, 14, 21}, {0, 4, 14, 16}, {0, 14, 16, 
    21}, {0, 5, 12, 21}, {0, 5, 16, 21}, {2, 3, 4, 22}, {2, 3, 4, 
    5}, {3, 4, 7, 22}, {3, 4, 6, 7}, {0, 2, 4, 22}, {0, 4, 7, 22}, {0,
     2, 3, 22}, {0, 3, 7, 22}, {0, 2, 3, 23}, {1, 2, 5, 24}, {1, 2, 
    23, 24}, {0, 2, 5, 24}, {0, 2, 23, 24}, {0, 1, 5, 24}, {0, 1, 23, 
    24}, {6, 7, 18, 25}, {3, 6, 7, 25}, {0, 7, 18, 25}, {0, 3, 7, 
    25}, {6, 18, 25, 26}, {3, 6, 25, 26}, {0, 18, 25, 26}, {0, 3, 25, 
    26}, {6, 18, 26, 27}, {3, 6, 26, 27}, {0, 18, 26, 27}, {0, 3, 26, 
    27}, {6, 18, 27, 28}, {3, 6, 27, 28}, {0, 18, 27, 28}, {0, 3, 27, 
    28}, {5, 6, 18, 28}, {3, 5, 6, 28}, {0, 5, 18, 28}, {0, 3, 5, 
    28}, {2, 3, 23, 29}, {2, 3, 5, 29}, {0, 3, 5, 29}, {0, 3, 23, 
    29}, {2, 23, 29, 30}, {2, 5, 29, 30}, {0, 5, 29, 30}, {0, 23, 29, 
    30}, {2, 23, 30, 31}, {2, 5, 30, 31}, {0, 5, 30, 31}, {0, 23, 30, 
    31}, {2, 23, 31, 32}, {2, 5, 31, 32}, {0, 5, 31, 32}, {0, 23, 31, 
    32}, {1, 2, 23, 32}, {1, 2, 5, 32}, {0, 1, 5, 32}, {0, 1, 23, 
    32}};

-- Investigate cohomology cones
-- fano(4,10):
B = ideal V
S = (coefficientRing ring B)[gens ring B, DegreeRank=>numgens ring B]
B = sub(B,S)
Ext^2(comodule B, S)
  -- get x_0*x_1*x_6, x_0*x_5*x_6
  -- remember: allow these to be as negative as desired, rest of the variables must be positive.
  -- Still: get a cone in RR^n (n is 7 here).
  degs = degrees ring V
  for i from 0 to numgens ring V list if (x_0*x_1*x_6)%x_i == 0 then - degs_i else degs_i
  

---------------------------------------------------
-- remove code below this line (18 May 2019) !!! --
---------------------------------------------------

-- This changes the function from ReflexivePolytopesDB
parseKS String := (str) -> (
    -- result is a List of pairs of strings.
    locA := regex("<b>Result:</b>\n", str);
    locB := regex("#NF", str);
    if locB === null then locB = regex("Exceeded", str);
    --if locA === null or locB === null then error "data not in correct Kreuzer-Skarke format";
    firstloc := if locA === null then 0 else locA#0#0 + locA#0#1;
    lastloc := if locB === null then #str else locB#0#0;
    --firstloc := locA#0#0 + locA#0#1;
    --lastloc := locB#0#0;
    cys := substring(firstloc, lastloc-firstloc, str);
    cys = lines cys;
    cys = select(cys, s -> #s > 0);
    starts := positions(cys, s -> s#0 != " ");
    starts = append(starts, #cys);
    for i from 0 to #starts-2 list (
        cys_(starts#i) | " id:" | i | "\n" |  demark("\n", cys_{starts#i+1 .. starts#(i+1)-1})
        )
    )

-- expect that str is something like:
str = ///4 5  M:53 5 N:9 5 H:3,43 [-80] id:0
   1   0   2   4 -10
   0   1   3   5  -9
   0   0   4   0  -4
   0   0   0   8  -8
   ///

matrixFromKS = method()
matrixFromKS String := (str) -> (
    matrixFromString concatenate between("\n", drop(lines str, 1))
    )

matrixFromKSEntry = method()
matrixFromKSEntry String := (str) -> (
    matrixFromString concatenate between("\n", drop(lines str, 1))
    )

///
  assert(matrixFromKS str == matrix {{1, 0, 2, 4, -10}, {0, 1, 3, 5, -9}, {0, 0, 4, 0, -4}, {0, 0, 0, 8, -8}})
///
  
  
