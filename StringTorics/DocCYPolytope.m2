doc ///
    Key
        "working with reflexive polytopes"
    Headline
        constructing reflexive polytopes, and computing with them
    Description
        Text
          A reflexive polytope is a full dimensional lattice polytope (all vertices are
          integer points) containing the origin in its interior, whose polar dual
          $\{m \mid \langle m, x \rangle \ge -1 \text{ for all } x\}$ is also a lattice polytope.
          Then the origin is its only interior lattice point, and the polar dual is also
          reflexive.  In this package, a reflexive polytope is an object of type
          @TO ReflexivePolytope@, and is thought of as lying in the "N" lattice: its lattice
          points give the rays of the toric varieties in which the Batyrev Calabi-Yau
          hypersurfaces live.
        Text
          @SUBSECTION "Where to find reflexive polytopes"@
        Text
          Reflexive polytopes are classified, up to lattice isomorphism (i.e. up to $GL(d, \mathbb{Z})$),
          in dimensions 2, 3 and 4.
        Text
          @UL {
              {"Dimension 2: there are 16 reflexive polygons, listed in ", TO "reflexive polygons", "."},
              {"Dimension 3: there are 4319; ", TO "ReflexivePolytopesDB::kreuzerSkarkeDim3", " gives the list (Kreuzer and Skarke)."},
              {"Dimension 4: there are 473,800,776 (Kreuzer and Skarke); ", TO "ReflexivePolytopesDB::kreuzerSkarke",
                  " gives them, by Hodge numbers of the Calabi-Yau 3-folds."},
              {"Any dimension: a reflexive weight system (see ", TO "PALPInterface::weightSystem", " and ",
                  TO "PALPInterface::palpIsReflexive", ") gives a reflexive polytope, whose vertices (in the N lattice) are given by ",
                  TO "PALPInterface::palpNVertices", "; see ", TO reflexivePolytope, " for an example."},
              {"Smooth Fano toric varieties: the rays of a smooth Fano toric variety are the vertices of a reflexive polytope. ",
                  TO "NormalToricVarieties::smoothFanoToricVariety", " gives all of them in dimensions at most 6 ",
                  "(there are 1, 5, 18, 124, 866 and 7622 of them in dimensions 1 to 6)."}
              }@
        Text
          The entries of the Kreuzer-Skarke lists, and lists or matrices of vertices, can be given
          to @TO reflexivePolytope@.
        Example
          H = reflexivePolytope {{1, 0}, {1, 1}, {0, 1}, {-1, 0}, {-1, -1}, {0, -1}}
          vertices polar H
          topes = kreuzerSkarkeDim3();
          #topes
          Q = reflexivePolytope topes#1000
          latticePoints Q
          X = smoothFanoToricVariety(4, 30);
          QX = reflexivePolytope rays X
          assert(vertices QX === sort rays X)
          (hh^(1,1) QX, hh^(1,2) QX)
        Text
          Two lattice polytopes are lattice isomorphic exactly when the matrices of their vertices
          have the same normal form, @TO "PALPInterface::palpNormalForm"@.  Here we change the
          coordinates of {\tt Q} by a matrix in $GL(3, \mathbb{Z})$.
        Example
          g = matrix {{1, 2, 0}, {0, 1, 0}, {3, 0, 1}};
          Q' = reflexivePolytope(g * transpose matrix vertices Q)
          vertices Q' == vertices Q
          palpNormalForm transpose matrix vertices Q' == palpNormalForm transpose matrix vertices Q
    	Text
    	    @SUBSECTION "Constructors for reflexive polytopes"@
	Text
    	    @UL {
        	TO reflexivePolytope,
                TO (reflexivePolytope, List, List),
                TO (reflexivePolytope, String),
                TO (dump, ReflexivePolytope)
    	    }@
    	Text
    	    @SUBSECTION "Useful functions"@
	Text
    	    @UL {
--                TO (normalForm, ReflexivePolytope),
        	TO (polar, ReflexivePolytope),
                TO (isWellDefined, ReflexivePolytope),
                TO (label, ReflexivePolytope),
                TO (isomorphism, ReflexivePolytope, ReflexivePolytope),
                TO "PALPInterface::palpNormalForm"
    	    }@
    	Text
    	    @SUBSECTION "Face structure and combinatorics"@
	Text
    	    @UL {
                TO (vertices, ReflexivePolytope),
                TO (dim, ReflexivePolytope),
        	TO (annotatedFaces, ReflexivePolytope),
                TO (latticePoints, ReflexivePolytope),
                TO (faceDimensions, ReflexivePolytope),
                TO (faceDimension, ReflexivePolytope, ZZ),
                TO (automorphisms, ReflexivePolytope),
                TO (automorphismGroupGenerators, ReflexivePolytope),
                TO (automorphismsAsPermutations, ReflexivePolytope)
--                TO (genus, ReflexivePolytope, List)
--                should have Erhart polynomial too!
            }@
    	Text
    	    @SUBSECTION "Triangulations of a reflexive polytope"@
        Text
            A (Batyrev) Calabi-Yau n-fold is determined by a (n+1)-dimensional reflexive
            polytope, and a fine, regular, star triangulation of the set of all
            lattice points not in the interior of facets.
	Text
    	    @UL {
                TO (findOneFRST, ReflexivePolytope),
        	TO (findAllFRSTs, ReflexivePolytope),
                TO "Triangulations::refinesFaceFan",
    	    }@
        Text
    	    @SUBSECTION "Features common to all Calabi-Yau hypersurfaces arising from a polytope"@
	Text
    	    @UL {
                TO (rays, ReflexivePolytope),
        	TO (degrees, ReflexivePolytope),
                TO (basisIndices, ReflexivePolytope),
                TO (isFavorable, ReflexivePolytope),
                TO (hh, Sequence, ReflexivePolytope),
    	    }@

    SeeAlso
        "creating and using Batyrev Calabi-Yau hypersurfaces"
        "working with intersection numbers and intersection rings"
        "working with complete intersections in toric varieties"
        "working with cohomology of line bundles and sheaves in torics"
        "topological equivalence of Calabi-Yau 3-folds"
        "Gopakumar-Vafa invariants of (general in complex moduli) Calabi-Yau 3-folds"
        "birational geometry of Calabi-Yaus"
        "creating and using CYDatabase's"
        "worked examples and example workflows using StringTorics"
///

doc ///
  Key
    "reflexive polygons"
  Headline
    the 16 reflexive polygons
  Description
    Text
      Up to lattice isomorphism (i.e. up to $GL(2, \mathbb{Z})$), there are exactly 16 reflexive
      polygons; see e.g. the pictures in Cox, Little and Schenck, {\it Toric Varieties}, p. 382.
      Here they are, each given by its vertices in PALP normal form
      (@TO "PALPInterface::palpNormalForm"@), sorted by the number of boundary lattice points,
      then by the number of vertices.  (This list was found by taking the reflexive convex
      hulls of the subsets of the lattice points of the three maximal reflexive polygons, and
      removing duplicates by their normal forms.)
    Example
      polygons = {
          {{1, 0}, {0, 1}, {-1, -1}},
          {{1, 0}, {0, 1}, {-2, -1}},
          {{1, 0}, {-1, 0}, {0, 1}, {1, -1}},
          {{1, 0}, {0, 1}, {0, -1}, {-1, 0}},
          {{1, 0}, {0, 1}, {-1, -1}, {-1, 1}},
          {{1, 0}, {0, 1}, {0, -1}, {-1, 0}, {1, 1}},
          {{1, 0}, {0, 1}, {-3, -2}},
          {{1, 0}, {0, 1}, {0, -1}, {-2, 1}},
          {{1, 0}, {0, 1}, {0, -1}, {-1, 1}, {-1, -1}},
          {{1, 0}, {0, 1}, {1, -1}, {-1, 1}, {0, -1}, {-1, 0}},
          {{1, 0}, {0, 1}, {-1, 1}, {-1, -2}},
          {{1, 0}, {0, 1}, {-1, 1}, {1, -1}, {-1, -1}},
          {{1, 0}, {1, 2}, {-3, -2}},
          {{1, 0}, {1, 2}, {-1, -2}, {-1, 0}},
          {{1, 0}, {0, 1}, {-2, 1}, {1, -2}},
          {{1, 0}, {1, 3}, {-2, -3}}
          };
      Qs = apply(polygons, V -> reflexivePolytope V);
      apply(Qs, Q -> (#latticePoints Q - 1, #vertices Q)) -- (number of boundary points, number of vertices)
    Text
      The vertices of the first polygon are the rays of the fan of $\mathbb{P}^2$, those of the
      second, seventh and fourth give $\mathbb{P}(1,1,2)$, $\mathbb{P}(1,2,3)$ and
      $\mathbb{P}^1 \times \mathbb{P}^1$, and the hexagon gives the del Pezzo surface of degree 6.
    Text
      Some checks.  The 16 normal forms are distinct, and each entry is its own normal form; so
      no two of these polygons are isomorphic.  The polar dual of each is again in the list, and
      (the "12 theorem") the numbers of boundary lattice points of a reflexive polygon and of its
      polar dual add up to 12.  Four of them are self-dual.
    Example
      nf = V -> palpNormalForm transpose matrix V;
      nfs = apply(polygons, nf);
      assert(#unique nfs == 16)
      assert all(16, i -> nfs#i == transpose matrix polygons#i)
      dualIndex = apply(Qs, Q -> (N := nf vertices polar Q; position(nfs, M -> M == N)))
      assert all(16, i -> #latticePoints Qs#i + #latticePoints Qs#(dualIndex#i) - 2 == 12)
      selfDual = select(16, i -> dualIndex#i == i)
      assert(#selfDual == 4)
    Text
      The 5 smooth Fano toric surfaces (@TO "NormalToricVarieties::smoothFanoToricVariety"@) give 5 of
      these polygons (the convex hulls of their rays).
    Example
      smoothFano = apply(5, i -> (N := nf rays smoothFanoToricVariety(2, i); position(nfs, M -> M == N)))
      assert(#unique smoothFano == 5)
  Caveat
    The order of the vertices in each entry is that of the PALP normal form, but
    @TO reflexivePolytope@ sorts them; use @TO (reflexivePolytope, List, List)@ to keep this order.
    This list will move to the ReflexivePolytopesDB package.
  SeeAlso
    "working with reflexive polytopes"
    reflexivePolytope
    "PALPInterface::palpNormalForm"
    "ReflexivePolytopesDB::kreuzerSkarkeDim3"
    "NormalToricVarieties::smoothFanoToricVariety"
///

doc ///
  Key
    ReflexivePolytope
  Headline
    the type of reflexive polytopes
  Description
    Text
      An object {\tt Q} of this type represents a reflexive polytope (see
      @TO "working with reflexive polytopes"@), thought of as lying in the "N" lattice, from
      which Batyrev Calabi-Yau hypersurfaces in toric varieties are constructed (see
      @TO "creating and using Batyrev Calabi-Yau hypersurfaces"@).  Objects of this type are
      made with @TO reflexivePolytope@.
    Text
      {\tt Q} contains only its vertices (@TO (vertices, ReflexivePolytope)@) and an integer id
      (@TO (label, ReflexivePolytope)@).  Everything else (lattice points, faces, the polar
      vertices, the GLSM charges, Hodge numbers, automorphisms, triangulations) is computed
      when first needed, and cached in {\tt Q.cache}.  @TO (dump, ReflexivePolytope)@ writes
      {\tt Q} and its cached data to a string, from which @TO (reflexivePolytope, String)@
      recreates it.
    Text
      Indices refer to fixed orders.  The order of the vertices is fixed when {\tt Q} is made.
      The lattice points (@TO (latticePoints, ReflexivePolytope)@) are: first the vertices,
      in this order, then the other lattice points, sorted by the dimension of their
      minimal face, and then lexicographically, so that the origin comes last.  The
      @TO2((rays, ReflexivePolytope), "rays")@ are an initial part of this list, and the toric
      divisors are indexed by their positions.  Faces of {\tt Q} are given by lists of vertex
      indices (@TO (annotatedFaces, ReflexivePolytope)@).
    Text
      For example, the 3-dimensional cube is reflexive.  Its polar dual is the octahedron.
    Example
      Q = reflexivePolytope {{-1, -1, -1}, {1, -1, -1}, {-1, 1, -1}, {1, 1, -1},
          {-1, -1, 1}, {1, -1, 1}, {-1, 1, 1}, {1, 1, 1}}
      dim Q
      vertices Q
      latticePoints Q
      tally faceDimensions Q
      vertices polar Q
      assert isWellDefined Q
    Text
      The cache of {\tt Q} now contains the face data (and the polar vertices).
    Example
      sort keys Q.cache
    Text
      The polytope can be given to the @TO "Polyhedra::Polyhedra"@ package as {\tt polytope Q},
      but the face data computed there (e.g. the order of the lattice points) does not follow
      the conventions above.
  SeeAlso
    "working with reflexive polytopes"
    reflexivePolytope
    CalabiYauInToric
///
 
doc ///
  Key
    reflexivePolytope
    (reflexivePolytope, List)
    (reflexivePolytope, Matrix)
    (reflexivePolytope, KSEntry)
    (reflexivePolytope, Polyhedron)
    [reflexivePolytope, ID]
  Headline
    construct a reflexive polytope
  Usage
    Q = reflexivePolytope pts
    Q = reflexivePolytope tope
    Q = reflexivePolytope P
  Inputs
    pts:List
      of lists of integers, lattice points whose convex hull is reflexive (they need not all be
      vertices), or a @TO Matrix@ over @TO ZZ@ whose columns are these points
    tope:KSEntry
      an entry of the Kreuzer-Skarke list of 4-dimensional reflexive polytopes
    P:Polyhedron
      a reflexive polytope, from the @TO "Polyhedra::Polyhedra"@ package
    ID => ZZ
      an integer label for {\tt Q}, see @TO (label, ReflexivePolytope)@.  The default
      (@TO null@) means 0, except for a {\tt KSEntry}, where it means the id of the entry.
  Outputs
    Q:ReflexivePolytope
  Description
    Text
      Given a list (or matrix) of lattice points, {\tt Q} is their convex hull.  This gives an
      error if the convex hull is not full dimensional, does not have the origin in its
      interior, or is not reflexive.  The vertices of {\tt Q}, and of its polar dual, are sorted.
    Example
      pts = {{-1, -1, -1, 1}, {-1, -1, -1, 0}, {-1, -1, 0, 0}, {-1, 0, -1, 0},
          {0, -1, -1, 0}, {0, 0, -1, 1}, {1, 1, 2, -1}, {0, 0, 0, 0}}
      Q = reflexivePolytope pts
      vertices Q
      Q1 = reflexivePolytope transpose matrix latticePoints Q;
      assert(vertices Q1 === vertices Q)
    Text
      A Kreuzer-Skarke entry (as returned by @TO "ReflexivePolytopesDB::kreuzerSkarke"@)
      lists the vertices of a polytope in the "M" lattice, as the columns of a matrix.  The
      result is its polar dual, in the "N" lattice.  The id of the entry (here 100) is used
      as the label of {\tt Q}.
    Example
      tope = KSEntry "4 11  M:100 11 N:8 7 H:3,81 [-156] id:100
         1   0   0   1   0   0   3  -2   3  -3  -3
         0   1   0   0   1   0  -2   3  -3   3  -3
         0   0   1   0   0   1  -2  -2  -2  -2   4
         0   0   0   2   2   3  -2  -2  -3  -3   3";
      Q2 = reflexivePolytope tope
      label Q2
      assert(vertices Q2 === vertices Q)
      assert((hh^(1,1) Q2, hh^(1,2) Q2) == (3, 81))
    Text
      A reflexive weight system gives a reflexive polytope.  @TO "PALPInterface::palpNVertices"@
      gives the matrix of its vertices (in the N lattice), which can be given to
      {\tt reflexivePolytope}.  Check first with @TO "PALPInterface::palpIsReflexive"@: for a
      weight system that is not reflexive, {\tt reflexivePolytope} gives an error.  Here is the
      weight system of the quintic 3-fold.
    Example
      ws = weightSystem {{5, 1, 1, 1, 1, 1}}
      assert palpIsReflexive ws
      Q4 = reflexivePolytope palpNVertices ws
      vertices Q4
      assert((hh^(1,1) Q4, hh^(1,2) Q4) == (1, 101))
    Text
      A reflexive @TO "Polyhedra::Polyhedron"@ can also be given.  The result is the same as
      from its list of vertices (in particular the vertices are sorted in the same way), except
      that {\tt P} is kept in the cache, to be used by functions that need the {\tt Polyhedra}
      package.  A Polyhedron carries no label, so give {\tt ID} to keep one.
    Example
      P = convexHull transpose matrix pts;
      Q3 = reflexivePolytope P;
      assert(vertices Q3 === vertices Q)
    Text
      To choose the orders of the vertices and of the polar vertices, use
      @TO (reflexivePolytope, List, List)@.  To recreate a reflexive polytope written by
      @TO (dump, ReflexivePolytope)@, use @TO (reflexivePolytope, String)@.
    Text
      None of the constructors computes the lattice points or the face data; these are
      computed when first needed (and cached in {\tt Q}).
  Caveat
    The vertices and polar vertices that these constructors compute (with normaliz, which does
    not detect integer overflow in all cases) are checked exactly only when the face data is
    first computed, or by @TO (isWellDefined, ReflexivePolytope)@.
  SeeAlso
    ReflexivePolytope
    "working with reflexive polytopes"
    (vertices, ReflexivePolytope)
    (polar, ReflexivePolytope)
    (isWellDefined, ReflexivePolytope)
    "ReflexivePolytopesDB::kreuzerSkarke"
    "ReflexivePolytopesDB::kreuzerSkarkeDim3"
    "PALPInterface::palpNVertices"
    "PALPInterface::palpNormalForm"
    "NormalToricVarieties::smoothFanoToricVariety"
///

doc ///
  Key
    (dump, ReflexivePolytope)
  Headline
    read and write a ReflexivePolytope to string
  Usage
    str = dump Q
  Inputs
    Q: ReflexivePolytope
  Outputs
    :String
      a string suitable for placing in a Macaulay2 database,
      designed so that reading it back intakes very little time and
      recomputation
  Description
    Text
      This dumps a ReflexivePolytope to a string (generally destined to be written to a file or
      database).  Only computed items are dumped.

      Here we see what happens if we dump a ReflexivePolytope that has just
      been constructed, and the same one after we have computed time-consuming
      features.
    Example
      verts = {{-1, -1, -1, 1}, {-1, -1, -1, 0}, {-1, -1, 0, 0}, {-1, 0, -1, 0},
          {0, -1, -1, 0}, {0, 0, -1, 1}, {1, 1, 2, -1}}
      Q = reflexivePolytope verts
      elapsedTime computeBasics Q
      dump Q
      Q1 = reflexivePolytope dump Q
      Q1 === Q
      elapsedTime computeBasics Q1
  SeeAlso
    (dump, CalabiYauInToric)
    (reflexivePolytope, String)
///

doc ///
  Key
    (reflexivePolytope, String)
  Headline
    read and write a ReflexivePolytope to string
  Usage
    Q = reflexivePolytope str
  Inputs
    str: String
      created using @TO (dump, ReflexivePolytope)@
  Outputs
    :ReflexivePolytope
      recreates the object without expensive recomputation
  Description
    Text
      This is the inverse to @TO (dump, ReflexivePolytope)@.
    Example
      verts = {{-1, -1, -1, 1}, {-1, -1, -1, 0}, {-1, -1, 0, 0}, {-1, 0, -1, 0},
          {0, -1, -1, 0}, {0, 0, -1, 1}, {1, 1, 2, -1}}
      Q = reflexivePolytope verts
      str1 = dump Q
      elapsedTime computeBasics Q
      str2 = dump Q
      Q1 = reflexivePolytope str1
      Q2 = reflexivePolytope str2
      dump Q1
      dump Q2
  Caveat
    Note that the name of the reconstructed object is the same as $Q$.  However, it is {\it not}
    the same object: it has different elements cached! (Strictly speaking it is the same, but
    realistically you might be surprised when it recomputes something!)
  SeeAlso
    (dump, CalabiYauInToric)
    (reflexivePolytope, String)
    (calabiYau, String, Function)
///

doc ///
  Key
    (dim, ReflexivePolytope)
  Headline
    dimension of a reflexive polytope
  Usage
    dim Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    :ZZ
      the dimension of this polytope
  Description
    Text
    Example
      verts = rays smoothFanoToricVariety(4, 30)
      Q = reflexivePolytope verts
      dim Q
  SeeAlso
    ReflexivePolytope
///

doc ///
  Key
    (vertices, ReflexivePolytope)
  Headline
    the vertices of a reflexive polytope, in the order used for vertex indices
  Usage
    vertices Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    :List
      of lists of integers, the vertices of {\tt Q}
  Description
    Text
      The order of this list is fixed when {\tt Q} is constructed, and all vertex indices refer
      to it: e.g. the faces in @TO (annotatedFaces, ReflexivePolytope)@ are lists of vertex
      indices, and @TO (latticePoints, ReflexivePolytope)@ begins with the vertices, in this order.
      The order is:
    Text
      @UL {
          {"sorted, for ", TO (reflexivePolytope, List), ", ", TO (reflexivePolytope, Matrix),
              " and ", TO (reflexivePolytope, KSEntry), ";"},
          {"the order given, for ", TO (reflexivePolytope, List, List), " (vertices and polar vertices);"},
          {"the order of ", TT "vertexList P", ", for ", TO (reflexivePolytope, Polyhedron), "."}
          }@
    Text
      Here the points given include a lattice point that is not a vertex (the origin).
    Example
      pts = {{1, 1, 2, -1}, {0, 0, -1, 1}, {0, -1, -1, 0}, {-1, 0, -1, 0},
          {-1, -1, 0, 0}, {-1, -1, -1, 1}, {-1, -1, -1, 0}, {0, 0, 0, 0}}
      Q = reflexivePolytope pts
      vertices Q
      assert(vertices Q === sort drop(pts, -1))
      assert(take(latticePoints Q, #vertices Q) === vertices Q)
    Text
      The vertices are stored in {\tt Q} itself (they are part of its input data, see
      @TO (isWellDefined, ReflexivePolytope)@), so this does no computation.
  SeeAlso
    (polar, ReflexivePolytope)
    (latticePoints, ReflexivePolytope)
    (rays, ReflexivePolytope)
    reflexivePolytope
///

doc ///
  Key
    (rays, ReflexivePolytope)
    [(rays, ReflexivePolytope), InteriorFacets]
  Headline
    the lattice points of a reflexive polytope which give the rays of its fans
  Usage
    rays Q
    rays(Q, InteriorFacets => true)
  Inputs
    Q:ReflexivePolytope
    InteriorFacets => Boolean
      whether to include the lattice points in the interiors of facets
  Outputs
    :List
      of lists of integers: the nonzero lattice points of {\tt Q} which are not in the interior of a facet
      (with {\tt InteriorFacets => true}: all nonzero lattice points)
  Description
    Text
      These are the lattice points whose minimal face has dimension at most $d-2$, where
      $d$ is the dimension of {\tt Q} (at most $d-1$ with {\tt InteriorFacets => true}).
      A Batyrev Calabi-Yau hypersurface is given by a fine regular star triangulation of
      these points, and the rays of the corresponding fan are exactly these points; the lattice
      points in the interiors of facets give divisors of the toric variety that do not meet
      the Calabi-Yau hypersurface, so are left out by default.
    Text
      The list is an initial part of @TO (latticePoints, ReflexivePolytope)@ (which is sorted
      by the dimension of the minimal face), so the $i$-th ray is the $i$-th lattice point.
      The toric divisors $D_i$ (e.g. in @TO (degrees, ReflexivePolytope)@ and
      @TO (basisIndices, ReflexivePolytope)@) are indexed by the positions in this list.
    Text
      For the cube, the 8 vertices and the 12 midpoints of the edges are the rays; the 6 centers
      of the facets are lattice points in the interiors of facets.
    Example
      Q = reflexivePolytope {{-1, -1, -1}, {1, -1, -1}, {-1, 1, -1}, {1, 1, -1},
          {-1, -1, 1}, {1, -1, 1}, {-1, 1, 1}, {1, 1, 1}};
      rays Q
      tally faceDimensions Q
      assert(#rays Q == 20)
      assert(#rays(Q, InteriorFacets => true) == 26)
      assert(rays Q === take(latticePoints Q, #rays Q))
    Text
      The lattice points are computed (and cached in {\tt Q}) the first time they are needed.
  SeeAlso
    (latticePoints, ReflexivePolytope)
    (faceDimensions, ReflexivePolytope)
    (degrees, ReflexivePolytope)
    (findAllFRSTs, ReflexivePolytope)
///

doc ///
  Key
    (polar, ReflexivePolytope)
  Headline
    the polar dual of a reflexive polytope
  Usage
    P = polar Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    P:ReflexivePolytope
      the polar dual $\{m \mid \langle m, x \rangle \ge -1 \text{ for all } x \in Q\}$ of {\tt Q}
  Description
    Text
      The polar dual of a reflexive polytope is again reflexive, and its vertices are the
      inner normal vectors of the facets of {\tt Q}, scaled to be primitive.  The vertices of
      {\tt P} are the polar vertices of {\tt Q}, in their order in {\tt Q}, and the polar vertices
      of {\tt P} are the vertices of {\tt Q}, in their order.  So {\tt polar polar Q} has the same
      vertices as {\tt Q}, in the same order.
    Text
      The polar vertices of {\tt Q} are known if {\tt Q} was made by
      @TO (reflexivePolytope, List, List)@ (then they are in the order given), or from a list,
      a matrix or a Kreuzer-Skarke entry (sorted).  Otherwise (for {\tt Q} made from a
      @TO "Polyhedra::Polyhedron"@) they are computed here, sorted, and stored in {\tt Q}.
    Example
      tope = KSEntry "4 9  M:22 9 N:14 8 H:10,18 [-16] id:0
             1   0   1   0   2   0  -2  -2  -2
             0   1   0   0  -1   1   1  -1   1
             0   0   2   0   1   1  -3  -1  -4
             0   0   0   1   1   1  -1  -1  -2";
      Q = reflexivePolytope tope
      P = polar Q
      vertices P
      assert(vertices polar P === vertices Q)
      (#latticePoints Q, #latticePoints P)
    Text
      For a reflexive polytope of dimension 4, the Hodge numbers of the Calabi-Yau 3-folds
      of {\tt Q} and of {\tt P} are exchanged (Batyrev's mirror symmetry).
    Example
      (hh^(1,1) Q, hh^(1,2) Q)
      assert((hh^(1,1) P, hh^(1,2) P) == (hh^(1,2) Q, hh^(1,1) Q))
  Caveat
    The id of {\tt P} is 0, and none of the data cached in {\tt Q} (besides the vertices) is
    carried over to {\tt P}.
  SeeAlso
    (vertices, ReflexivePolytope)
    (reflexivePolytope, List, List)
    (isWellDefined, ReflexivePolytope)
///

doc ///
  Key
    (reflexivePolytope, List, List)
    (reflexivePolytope, Matrix, Matrix)
  Headline
    a reflexive polytope from its vertices and the vertices of its polar, in given orders
  Usage
    Q = reflexivePolytope(V, W)
  Inputs
    V:List
      of lists of integers (or a @TO Matrix@ over @TO ZZ@ whose columns are these): the vertices of a reflexive polytope
    W:List
      of lists of integers (or a @TO Matrix@ over @TO ZZ@ whose columns are these): the vertices of its polar dual
    ID => ZZ
      the id of {\tt Q} (default: 0)
  Outputs
    Q:ReflexivePolytope
      with vertices {\tt V} and polar vertices {\tt W}, each in the order given
  Description
    Text
      Use this to fix the orders of the vertices and of the polar vertices, e.g. to match
      a paper, or a computation done elsewhere: the vertex indices (and the indices of
      the polar vertices, i.e. of the facets) used by {\tt Q} then agree with theirs.
      With the other constructors, both lists are sorted.
    Example
      V = {{-1, -1, -1, 1}, {-1, -1, -1, 0}, {-1, -1, 0, 0}, {-1, 0, -1, 0},
          {0, -1, -1, 0}, {0, 0, -1, 1}, {1, 1, 2, -1}};
      W = vertices polar reflexivePolytope V;
      Q = reflexivePolytope(reverse V, W)
      vertices Q
      take(latticePoints Q, 7)
      assert(vertices Q === reverse V)
      assert(vertices polar Q === W)
    Text
      Only the shapes of {\tt V} and {\tt W} are checked here: both must be nonempty lists of
      distinct lists of integers of the same length, each spanning a full dimensional polytope.
      That they are the vertices of a reflexive polytope and of its polar is checked exactly
      when the face data (e.g. @TO (latticePoints, ReflexivePolytope)@) is first computed,
      which gives an error otherwise, or by @TO (isWellDefined, ReflexivePolytope)@.
    Example
      Q1 = reflexivePolytope(V, drop(W, 1));
      isWellDefined Q1
  SeeAlso
    reflexivePolytope
    (vertices, ReflexivePolytope)
    (polar, ReflexivePolytope)
    (isWellDefined, ReflexivePolytope)
///

doc ///
  Key
    (degrees, ReflexivePolytope)
  Headline
    the GLSM charge matrix: the degrees of the toric divisors
  Usage
    degrees Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    :List
      of $n$ lists of $n-d$ integers, where $n$ is the number of @TO2((rays, ReflexivePolytope), "rays")@ of {\tt Q}, and $d$ is the dimension of {\tt Q}
  Description
    Text
      The $i$-th element is the class of the toric divisor $D_i$ (corresponding to the
      $i$-th ray $v_i$) in the divisor class group $\mathbb{Z}^{n-d}$ of the toric varieties
      of {\tt Q}, i.e. the degree of the $i$-th variable of their Cox rings.  Equivalently, the
      columns of {\tt matrix degrees Q} are a $\mathbb{Z}$-basis of the integer linear relations
      $\sum_i c_i v_i = 0$ among the rays.
    Text
      The basis of the class group is $D_b$, for $b$ in a set $B$ of $n-d$ ray indices, so these
      degrees form an identity matrix on the rows in $B$.  $B$ is chosen to contain the
      non-favorable divisors (lattice points in the interiors of 2-faces whose dual faces have
      interior points); @TO (basisIndices, ReflexivePolytope)@ gives $B$, with each non-favorable
      divisor $i$ replaced by the pairs $(i, j)$.
    Text
      Here is a non-favorable example: $h^{1,1} = 10$, but there are only $13 - 4 = 9$ degree
      columns; the divisor $D_{12}$ splits into 2 divisors on the Calabi-Yau hypersurface.
    Example
      tope = KSEntry "4 9  M:22 9 N:14 8 H:10,18 [-16] id:0
             1   0   1   0   2   0  -2  -2  -2
             0   1   0   0  -1   1   1  -1   1
             0   0   2   0   1   1  -3  -1  -4
             0   0   0   1   1   1  -1  -1  -2";
      Q = reflexivePolytope tope;
      transpose matrix degrees Q
      basisIndices Q
      hh^(1,1) Q
      assert(transpose matrix rays Q * matrix degrees Q == 0)
    Text
      The result is cached in {\tt Q}, together with the basis indices.
  Caveat
    $B$ is found by a search (pseudo-random, but reproducible), so it is not canonical, and
    may change in later versions.  If there is no such $B$ (i.e. no basis of the class group
    of toric divisors containing all the non-favorable divisors) this gives an error;
    this happens, e.g., for the polytope with $h^{1,1} = 10$ and id 6 in the Kreuzer-Skarke list.
    The treatment of non-favorable divisors assumes {\tt dim Q} is 4.
  SeeAlso
    (basisIndices, ReflexivePolytope)
    (rays, ReflexivePolytope)
    (isFavorable, ReflexivePolytope)
    (hh, Sequence, ReflexivePolytope)
///

doc ///
  Key
    (latticePoints, ReflexivePolytope)
  Headline
    lattice points on a reflexive polytope
  Usage
    latticePoints Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    :List
      of lists of integers: the lattice points, sorted by (increasing) dimension of the minimal face they sit on
  Description
    Text
      This function returns the list of lattice points of a @TO
      ReflexivePolytope@.  The lattice points are sorted in some
      manner, such that the minimal face dimension of a lattice point
      is monotone increasing in this list.  As the origin is an
      interior lattice point (the only one too), its face dimension is the dimension of
      the polytope.

      Here is an example, taken from the Kreuzer-Skarke database.
    Example
      verts = {
          {0, 0, -1, -1},
          {-1, -1, -1, 0},
          {-1, -1, -1, 1},
          {-1, -1, 0, 0},
          {-1, 0, -1, -1},
          {0, -1, -1, 0},
          {0, 0, -1, 2},
          {0, 0, 2, -1},
          {0, 1, -1, -1},
          {1, 1, -1, 2}
          }
      Q = reflexivePolytope verts
      transpose matrix latticePoints Q
      faceDimensions Q -- this should match latticePoints...
      for i from 0 to #latticePoints Q - 1 list faceDimension(Q, i)
      #rays Q === #latticePoints Q - 3
      sort vertices Q == sort verts
      #rays Q
  SeeAlso
    (faceDimensions, ReflexivePolytope)
    (faceDimension, ReflexivePolytope, ZZ)
    (annotatedFaces, ReflexivePolytope)
///

doc ///
  Key
    faceDimensions
    (faceDimensions, ReflexivePolytope)
  Headline
    minimal face dimensions of the lattice points
  Usage
    faceDimensions Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    :List
  Description
    Text
      Each lattice point of $Q$ lies on a unique smallest face of $Q$.
      The dimension of this face is its {\bf face dimension}.

      This function returns the list of the face dimension of each lattice point.
    Example
      verts = {
          {0, 0, -1, -1},
          {-1, -1, -1, 0},
          {-1, -1, -1, 1},
          {-1, -1, 0, 0},
          {-1, 0, -1, -1},
          {0, -1, -1, 0},
          {0, 0, -1, 2},
          {0, 0, 2, -1},
          {0, 1, -1, -1},
          {1, 1, -1, 2}
          }
      Q = reflexivePolytope verts
      transpose matrix latticePoints Q
      faceDimensions Q -- this should match latticePoints...
      for i from 0 to #latticePoints Q - 1 list faceDimension(Q, i)
    Text
      Thus, there are 10 vertices, 4 lattice points which are interior to
      an edge, 2 which are interior to facets, and the origin.
  SeeAlso
    (faceDimension, ReflexivePolytope, ZZ)
    (latticePoints, ReflexivePolytope)
    (annotatedFaces, ReflexivePolytope)
///

doc ///
  Key
    faceDimension
    (faceDimension, ReflexivePolytope, ZZ)
  Headline
    minimal face dimension of a lattice point
  Usage
    faceDimension(Q, i)
  Inputs
    Q:ReflexivePolytope
    i:ZZ
  Outputs
    :ZZ
  Description
    Text
      Each lattice point of $Q$ lies on a unique smallest face of $Q$.
      The dimension of this face is its {\bf face dimension}.

      This function returns the list of the face dimension of the $i$-th lattice point.
    Example
      verts = {
          {0, 0, -1, -1},
          {-1, -1, -1, 0},
          {-1, -1, -1, 1},
          {-1, -1, 0, 0},
          {-1, 0, -1, -1},
          {0, -1, -1, 0},
          {0, 0, -1, 2},
          {0, 0, 2, -1},
          {0, 1, -1, -1},
          {1, 1, -1, 2}
          }
      Q = reflexivePolytope verts
      transpose matrix latticePoints Q
      faceDimensions Q -- this should match latticePoints...
      for i from 0 to #latticePoints Q - 1 list faceDimension(Q, i)
  SeeAlso
    (faceDimensions, ReflexivePolytope)
    (latticePoints, ReflexivePolytope)
    (annotatedFaces, ReflexivePolytope)
///

doc ///
  Key
    annotatedFaces
    (annotatedFaces, ReflexivePolytope)
  Headline
    a list of faces of a reflexive polytope together with lattice point and face information
  Usage
    annotatedFaces Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    :List
      each entry is a list containing: the dimension of the face, the indices of the
      vertices, the indices of all (boundary) lattice points in the face, the number
      of interior points in the face, and the number of interior points in the dual face
  Description
    Text
    Example
      verts = {
          {0, 0, -1, -1},
          {-1, -1, -1, 0},
          {-1, -1, -1, 1},
          {-1, -1, 0, 0},
          {-1, 0, -1, -1},
          {0, -1, -1, 0},
          {0, 0, -1, 2},
          {0, 0, 2, -1},
          {0, 1, -1, -1},
          {1, 1, -1, 2}
          }
      Q = reflexivePolytope verts
      transpose matrix latticePoints Q
      faceDimensions Q -- this should match latticePoints...
      for i from 0 to #latticePoints Q - 1 list faceDimension(Q, i)
      netList annotatedFaces Q
    Text
      You can see how these are constructed.  First, we compute also the polar dual of Q
    Example
      P = polar Q
      # latticePoints P -- P has 29 lattice points
      transpose matrix latticePoints P
      # vertices Q -- Q has 10 vertices
      # vertices P -- Q has 11 maximal faces
      (matrix vertices P) * (transpose matrix vertices Q)


  SeeAlso
    (latticePoints, ReflexivePolytope)
    (faceDimensions, ReflexivePolytope)
    (polar, ReflexivePolytope)
///

doc ///
  Key
    (automorphisms, ReflexivePolytope)
  Headline
    lattice automorphisms of a reflexive polytope
  Usage
    L = automorphisms Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    L:List
      of matrices over @TO ZZ@, the lattice automorphisms of {\tt Q}
  Description
    Text
      Returns the list of all integer matrices $M$ such that $M$ maps the vertex set of $Q$ to
      itself (sorted by their lists of rows).  The results are cached; {\tt dump} writes them
      as lists of rows.

      For large groups, use @TO automorphismGroupGenerators@ and @TO automorphismGroupOrder@,
      which do not list the whole group.  The option {\tt Limit} (default 10000) bounds the
      order of the group to be listed: if the group is larger, this gives an error.  Use for
      example {\tt automorphisms(Q, Limit => infinity)} to list it anyway.  (The largest
      automorphism group of a reflexive polytope of dimension 4 has order 1152.)
    Example
      A = transpose matrix {
           {-1, -1, 0}, {-1, -1, 2}, {-1, 1, -1}, {-1, 1, 1},
           {0, -1, 0}, {0, -1, 1}, {1, 1, -1}
           }
      Q = reflexivePolytope A
      isReflexive Q, dim Q
      automorphisms Q
  SeeAlso
    (automorphisms, Polyhedron)
    automorphismsAsPermutations
    automorphismGroupGenerators
    automorphismGroupOrder
///

doc ///
  Key
    automorphismGroupGenerators
    (automorphismGroupGenerators, ReflexivePolytope)
    automorphismGroupOrder
    (automorphismGroupOrder, ReflexivePolytope)
  Headline
    generators and order of the automorphism group of a reflexive polytope
  Usage
    L = automorphismGroupGenerators Q
    n = automorphismGroupOrder Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    L:List
      of matrices over @TO ZZ@ generating the group of lattice automorphisms of $Q$
    n:ZZ
      the order of this group
  Description
    Text
      These give the group of lattice automorphisms of $Q$ (the integer matrices mapping $Q$
      to itself, as listed by @TO (automorphisms, ReflexivePolytope)@) without listing all of
      its elements, so they are useful when the group is large.  The list of generators is
      empty if the group is trivial.

      An automorphism permutes the vertices of $Q$ and the vertices of its polar, preserving
      the matrix of pairings between them, and is determined by the images of a basis among
      the vertices.  The group is found one basis vertex at a time (a stabilizer chain), so
      that the work is about the sum of the orbit sizes, rather than the order of the group.
      The vertices and the polar vertices may be in any order, e.g. as given to {\tt reflexivePolytope(V, W)}.

      For example, the polytope whose polar is the simplex of the quintic threefold has the
      symmetric group $S_5$ as automorphism group.  In dimension 9, the analogous group is
      $S_{10}$, of order 3628800, too large to list: @TO (automorphisms, ReflexivePolytope)@
      gives an error here, unless its option {\tt Limit} is large enough.
    Example
      V = {{4,-1,-1,-1}, {-1,4,-1,-1}, {-1,-1,4,-1}, {-1,-1,-1,4}, {-1,-1,-1,-1}};
      Q = polar reflexivePolytope V
      automorphismGroupGenerators Q
      automorphismGroupOrder Q
      #automorphisms Q
      d = 9;
      V9 = apply(d+1, i -> apply(d, j -> if i == j then d else -1));
      Q9 = polar reflexivePolytope V9;
      elapsedTime automorphismGroupOrder Q9
  SeeAlso
    (automorphisms, ReflexivePolytope)
    automorphismsAsPermutations
///

doc ///
  Key
    (isomorphism, ReflexivePolytope, ReflexivePolytope)
    (isIsomorphic, ReflexivePolytope, ReflexivePolytope)
  Headline
    a lattice isomorphism between two reflexive polytopes
  Usage
    M = isomorphism(Q, Q')
    isIsomorphic(Q, Q')
  Inputs
    Q:ReflexivePolytope
    Q':ReflexivePolytope
  Outputs
    M:Matrix
      over @TO ZZ@, invertible over @TO ZZ@, with $M Q = Q'$; or @TO null@ if there is none.
      {\tt isIsomorphic} returns a @TO Boolean@: whether there is one.
  Description
    Text
      A lattice isomorphism from $Q$ to $Q'$ is a matrix $M \in GL(d, \mathbb{Z})$ mapping $Q$ onto
      $Q'$ (there is no translation, as both contain the origin as their only interior lattice
      point).  This function finds one, if it exists.  The vertex orders of {\tt Q} and {\tt Q'}
      do not matter.
    Text
      Here {\tt Q'} is the image of {\tt Q} under a change of coordinates, with its vertices
      listed in another order.
    Example
      tope = KSEntry "4 9  M:22 9 N:14 8 H:10,18 [-16] id:0
             1   0   1   0   2   0  -2  -2  -2
             0   1   0   0  -1   1   1  -1   1
             0   0   2   0   1   1  -3  -1  -4
             0   0   0   1   1   1  -1  -1  -2";
      Q = reflexivePolytope tope;
      g = matrix {{1, 2, 0, 0}, {0, 1, 0, 0}, {0, 3, 1, 0}, {1, 0, 0, 1}};
      Q' = reflexivePolytope reverse entries transpose(g * transpose matrix vertices Q);
      M = isomorphism(Q, Q')
      assert(set entries transpose(M * transpose matrix vertices Q) === set vertices Q')
      isIsomorphic(Q, Q')
    Text
      The isomorphisms from $Q$ to $Q'$ are the products $M A$, for $A$ in
      @TO (automorphisms, ReflexivePolytope)@ applied to $Q$.
    Example
      isos = apply(automorphisms Q, A -> M * A)
      assert(#isos == automorphismGroupOrder Q)
    Text
      A reflexive polytope and its polar dual are usually not isomorphic.
    Example
      isomorphism(Q, polar Q) === null
      isIsomorphic(Q, polar Q)
    Text
      To sort many polytopes into isomorphism classes, it is usually better to compare normal
      forms (@TO "PALPInterface::palpNormalForm"@), as these can be computed once per polytope.
    Text
      The method compares the slack matrices $\langle w_k, v_i \rangle + 1$ of {\tt Q} and {\tt Q'}
      (with $v_i$ the vertices and $w_k$ the polar vertices), and does not use the
      {\tt Polyhedra} package.  The polar vertices are computed (and cached) if they are not
      yet known.  The options of the general functions @TO isomorphism@ and @TO isIsomorphic@
      are ignored.
  SeeAlso
    (automorphisms, ReflexivePolytope)
    automorphismGroupGenerators
    "PALPInterface::palpNormalForm"
    "working with reflexive polytopes"
///

doc ///
  Key
    automorphismsAsPermutations
    (automorphismsAsPermutations, ReflexivePolytope)
  Headline
    lattice automorphisms as permutations of the lattice points
  Usage
    L = automorphismsAsPermutations Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    L:List
      of lists of integers, each a permutation of the indices $0, \ldots, n-1$
      where $n$ is the number of non-zero lattice points (rays) of $Q$
  Description
    Text
      Returns the lattice automorphisms of $Q$, but represented as permutations
      of the indices of @TT "rays Q"@ (the non-zero lattice points).

      For each automorphism matrix $M$, the corresponding permutation $\sigma$ satisfies:
      $M \cdot v_i = v_{\sigma(i)}$, where $v_i$ are the rays of $Q$.

      As for @TO (automorphisms, ReflexivePolytope)@, the option {\tt Limit} (default 10000)
      bounds the order of the group: if it is larger, this gives an error.
    Example
      A = transpose matrix {
           {-1, -1, 0}, {-1, -1, 2}, {-1, 1, -1}, {-1, 1, 1},
           {0, -1, 0}, {0, -1, 1}, {1, 1, -1}
           }
      Q = reflexivePolytope A
      rays Q -- meaning rays of the corresponding simplicial fan
      automorphismsAsPermutations Q
      automorphisms Q
  SeeAlso
    (automorphisms, ReflexivePolytope)
    (automorphisms, Polyhedron)
    (rays, ReflexivePolytope)
///

doc ///
  Key
    findAllFRSTs
    (findAllFRSTs, ReflexivePolytope)
    (findAllFRSTs, Matrix)
    (findAllFRSTs, NormalToricVariety)
  Headline
    all fine, regular, star triangulations, as fans
  Usage
    findAllFRSTs Q
    findAllFRSTs A
    findAllFRSTs V
  Inputs
    Q:ReflexivePolytope
    A:Matrix
      over ZZ, whose columns are nonzero points, with the origin in the interior of their
      convex hull
    V:NormalToricVariety
      its rays are used as the columns of $A$
  Outputs
    :List
      of @TO "Triangulations::Triangulation"@ objects: for $Q$, sorted by their lists of
      maximal cones
  Consequences
    Item
      For a reflexive polytope, the list is cached in $Q$ (but not written by @TO dump@)
  Description
    Text
      Given a matrix $A$, this returns all fine, regular triangulations of the columns of $A$
      together with the origin, which are star at the origin (every maximal simplex contains
      it).  Each is given as the fan of cones over the boundary simplices: a Triangulation
      on $A$ whose maximal cones are lists of column indices (the origin does not appear).
      This is @TO "Triangulations::starTriangulations"@.

      Given a reflexive polytope $Q$, the points are the rays of $Q$ (the nonzero lattice
      points not interior to facets), in the order of @TT "rays Q"@, so each maximal cone
      is a list of indices into @TT "rays Q"@.  All the triangulations share one matrix,
      kept in $Q$.  Every cone lies in a facet of the polytope, so these fans refine its
      face fan; the fine regular fans on the rays that do not are found by
      @TO (findAllFRVTs, ReflexivePolytope)@.
    Example
      tope = KSEntry "4 6  M:33 6 N:11 6 H:6,30 [-48] id:8
        1   0   0   3  -3  -3
        0   1   0   0  -2   2
        0   0   1   4  -6   2
        0   0   0   6  -6   0
        "
      Q = reflexivePolytope tope
      #rays Q == 10
      elapsedTime Ts = findAllFRSTs Q;
      #Ts
      T = first Ts
      assert all(Ts, T -> refinesFaceFan T and isFine T)
      V = normalToricVariety(rays Q, max T)
      assert(isWellDefined V and isSimplicial V and isProjective V)
      X = calabiYau(Q, T)
      hh^(1,1) X
    Text
      The same triangulations, computed from the matrix (in another order, and on a different
      matrix).
    Example
      A = transpose matrix rays Q
      Ts2 = findAllFRSTs A;
      assert(sort apply(Ts2, max) == apply(Ts, max))
  Caveat
    This computes all of the triangulations (using topcom), which is only practical for small
    $h^{1,1}$.  For one triangulation, see @TO (findOneFRST, ReflexivePolytope)@.
  SeeAlso
    (findOneFRST, ReflexivePolytope)
    (findAllFRVTs, ReflexivePolytope)
    (calabiYau, ReflexivePolytope, Triangulation)
    reflexivePolytope
    normalToricVariety
///

doc ///
  Key
    findAllFRVTs
    (findAllFRVTs, ReflexivePolytope)
  Headline
    all fine, regular simplicial fans on the rays of a reflexive polytope which do not refine its face fan
  Usage
    findAllFRVTs Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    :List
      of @TO "Triangulations::Triangulation"@ objects, sorted by their lists of maximal cones
  Consequences
    Item
      The list is cached in $Q$ (but not written by @TO dump@).  The fine, regular, star
      triangulations are cached too, if they were not already.
  Description
    Text
      This returns the complete simplicial fans whose rays are exactly the rays of $Q$ (the
      nonzero lattice points not interior to facets), which are regular (so the toric variety
      is projective), but which do not refine the face fan of $Q$: some cone does not lie in a
      facet.  The hypersurfaces in such toric varieties are not Batyrev's Calabi-Yau
      hypersurfaces.  As for @TO (findAllFRSTs, ReflexivePolytope)@, each fan is a
      Triangulation on the rays of $Q$, in the order of @TT "rays Q"@, and all of them share
      one matrix, kept in $Q$.

      The fine regular fans on the rays are exactly the union of these and the fans from
      @TO (findAllFRSTs, ReflexivePolytope)@.
    Example
      Q = reflexivePolytope {{-1,-1,0,1}, {-1,-1,0,2}, {-1,-1,1,1}, {-1,2,0,-1}, {-1,2,1,0}, {2,-1,-1,-1}};
      #rays Q
      Fs = findAllFRVTs Q;
      #Fs
      #findAllFRSTs Q
      assert all(Fs, T -> isFine T and isRegularTriangulation T and not refinesFaceFan T)
      assert(#Fs + #findAllFRSTs Q == #simplicialFans transpose matrix rays Q)
  Caveat
    This computes all fine regular fans on the rays (using topcom), so it is only practical for
    small $h^{1,1}$.  Fans using lattice points interior to facets are not included (yet).
  SeeAlso
    (findAllFRSTs, ReflexivePolytope)
    "Triangulations::simplicialFans"
    "Triangulations::refinesFaceFan"
///

doc ///
  Key
    findOneFRST
    (findOneFRST, ReflexivePolytope)
  Headline
    one fine, regular, star triangulation of the rays of a reflexive polytope
  Usage
    T = findOneFRST Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    T:Triangulation
      a fan whose maximal cones are lists of indices into @TT "rays Q"@
  Description
    Text
      This returns one fine, regular, star triangulation of the lattice points
      @TT "rays Q"@ together with the origin (the rays are the nonzero lattice points of $Q$
      not interior to facets).  It is given as the fan of cones over the boundary simplices,
      so the origin does not appear: the result is a @TO "Triangulations::Triangulation"@
      whose matrix has the rays of $Q$ as columns, in the order of @TT "rays Q"@, and each
      maximal cone is a list of indices into @TT "rays Q"@.  Every cone lies in a facet of the
      polytope, so the fan refines the face fan, and it uses every ray.
    Example
      Q = reflexivePolytope {{-1,-1,1,1}, {-1,-1,1,2}, {-1,-1,3,1}, {-1,7,-5,-4}, {1,-1,0,0}};
      #rays Q
      T = findOneFRST Q
      max T
      assert(matrix T == transpose matrix rays Q)
      assert(isFine T and isRegularTriangulation T and refinesFaceFan T)
    Text
      The triangulation determines a Calabi-Yau hypersurface.
    Example
      X = calabiYau(Q, T)
      assert(triangulation X === T)
      hh^(1,1) X
    Text
      The computation uses @TO "Triangulations::oneStarTriangulation"@, which is fast even
      for large polytopes (one to two seconds at $h^{1,1} = 491$, with about 500 rays).  The
      answer is not cached in $Q$; all triangulations of $Q$ made by this package share one
      matrix (with its cached data), kept in $Q$.  To find all such triangulations, see
      @TO (findAllFRSTs, ReflexivePolytope)@.
  SeeAlso
    (findAllFRSTs, ReflexivePolytope)
    (calabiYau, ReflexivePolytope, Triangulation)
    (makeCY, ReflexivePolytope)
    "Triangulations::refinesFaceFan"
///

doc ///
  Key
    "normal form of a reflexive polytope"
  Headline
    algorithm for computing normal forms of polytopes
  Description
    Text
      The algorithm is described in kreuzer and skarke, arxiv 9805190v1.

      The basic idea: Find a normal form for a lattice polytope $\Delta$ in $\RR^d$, having
      $n$ vertices, and let's assume that the polytope $\Delta$ has dimension $d$ as well.
      Let $A$ be the $d \times n$ integer matrix whose columns are these vertices.

      The goal: find a normal form for $A$, such that two such lattice polytopes
      are the same up to an invertible integer change of basis
      if and only if they have the same normal form.

      The group $GL_d(\ZZ)$ acts on matrices $A$ on the left, and the
      symmetric group $S_n$ on the right.  We want to find a normal form under this
      group.

      Step 1: Compute the matrix $B$ ($m \times d$) whose rows are the vertices
      of the polar dual of $\Delta$.  This is determined up to a permutation in
      $S_m$, given $A$.

      Step 2: Compute the vertex pairing matrix $N = B \cdot A$. This matrix is unqiue
      up to a permutation of rows and a permutation of columns. (Does this require $\Delta$
      is reflexive?  Probably not...)

      Step 3: Choose the lexicographically largest matrix $N$ under swapping rows
      and columns.  What does this actually mean?  In any case, we get
      a normal form for the vertex pairing matrix.

      Step 4: Now we need to start changing $A$ itself (we still have the group
      $GL_d(\ZZ)$ to work with, and perhaps a subgroup of the symmetric group (s).
      After swapping columns of $A$ to match the vertex pairing matrix,
      we use Hermite reduction to make positive diagonal entries on $A$, and each
      upper triangular entry above is minimal.

      Step 4: Actually, we do step 4 for each possible choice of permutation of
      the vertices of $\Delta$, and we choose the lexicographically smallest one
      of all, and that is our normal form.  This could be a problem if the subgroup is
      large!

      Note: we have to define more carefully what largest in lexicographic order
      means.  We need to order two matrices $A$, $A'$ of the same size.  Do we use
      the usual lex order first via columns or via rows?  It might matter...
    Text
      Let's try this on an example reflexive polytope (first).  We will first see what PALP
      returns, then we will do it "by hand" ourselves.
    Example
      needsPackage "PALPInterface"
      M = matrix KSEntry "4 15  M:27 15 N:16 12 H:11,22 [-22] id:100
        1   0   0   0   0   1   0   1   1   0   0   0   0  -2  -1
        0   1   0   0   0   1   1   0  -1   0  -1  -2  -2   0  -1
        0   0   1   0  -1  -1   0  -1   0  -1  -1   0   2   1  -1
        0   0   0   1   0   0  -1   0   0  -1  -1  -1   1   2  -1
        "
      Q = reflexivePolytope M
      P = polar Q
      A = transpose matrix vertices Q
      B = matrix vertices P
      B*A
      tally flatten entries (B*A)

      S = matrix {{0, 0, -3, 2}, {-5, 3, 0, 0}, {-3, -6, 1, 0}, {-3, -2, -1, 1}}  
      Q2 = reflexivePolytope (S*M)
      P2 = polar Q2
      A2 = transpose matrix vertices Q2
      B2 = matrix vertices P2
      B2*A2
      tally flatten entries (B2*A2)
      palpNormalForm M
  SeeAlso
///

-*
VPM NF (v=15 f=12):
  2  0  2  1  0  0  0  1  3  0  1  3  5  0  0 =>  5  4  4  3  2  1  1  1  0  0  0  0  0  0  0
  1  2  2  0  0  1  3  0  0  1  0  0  0  0  0 =>  4  3  3  2  2  1  1  0  2  1  1  0  0  0  0
  2  1  0  2  2  3  0  3  2  1  1  0  0  0  0 =>  3  3  3  2  2  2  2  0  0  1  1  1  1  0  0
  1  1  2  1  0  0  1  0  1  0  0  1  3  2  0 =>  3  2  2  2  1  0  0  2  1  0  0  0  0  1  1
  1  1  1  2  1  1  0  1  1  0  0  0  2  3  0 =>  2  1  0  1  2  1  0  0  4  2  0  1  0  1  0
  0  0  0  0  2  0  1  1  1  3  4  4  0  0  5 =>  1  1  2  1  0  0  1  2  0  0  2  0  1  1  2
  1  1  2  0  0  0  2  0  1  1  1  2  2  0  1 =>  1  0  0  0  1  0  0  0  5  2  2  0  0  1  1
  1  0  0  1  2  1  0  2  2  2  3  3  1  0  3 =>  0  1  3  0  0  1  3  0  0  1  5  0  2  0  2
  0  1  1  0  1  0  2  0  0  2  2  2  0  1  3 =>  0  1  0  1  2  3  2  0  0  2  0  3  2  1  0
  0  1  1  2  1  0  0  0  0  0  0  0  2  5  1 =>  0  0  1  0  0  0  1  1  2  1  3  0  1  1  2
  0  0  0  1  2  0  0  1  1  2  3  3  1  2  4 =>  0  0  0  1  0  0  0  3  0  0  0  1  1  2  2
  0  1  0  2  2  1  0  1  0  1  1  0  0  4  2 =>  0  0  0  0  1  1  1  0  3  2  2  1  1  1  1

Poly NF try[0]:   C=0123456789abcde
   1   0   0   0   0   1   0   1   1   0   0   0   0  -2  -1 =>   1   0   0   0   0   1   0   1   1   0   0   0   0  -2  -1
   0   1   0   0   0   1   1   0  -1   0  -1  -2  -2   0  -1 =>   0   1   0   0   0   1   1   0  -1   0  -1  -2  -2   0  -1
   0   0   1   0  -1  -1   0  -1   0  -1  -1   0   2   1  -1 =>   0   0   1   0  -1  -1   0  -1   0  -1  -1   0   2   1  -1
   0   0   0   1   0   0  -1   0   0  -1  -1  -1   1   2  -1 =>   0   0   0   1   0   0  -1   0   0  -1  -1  -1   1   2  -1

Poly NF:  NormalForm=try[0]  #Sym(VPM)=1  #Sym(Poly)=1

V_perm made by Poly_Sym (order refers to VertNumList):
0123456789abcde
4 15  Normal form of vertices of P    perm=0123456789abcde
   1   0   0   0   0   1   0   1   1   0   0   0   0  -2  -1
   0   1   0   0   0   1   1   0  -1   0  -1  -2  -2   0  -1
   0   0   1   0  -1  -1   0  -1   0  -1  -1   0   2   1  -1
   0   0   0   1   0   0  -1   0   0  -1  -1  -1   1   2  -1
*-

///
-- how many different "tally" do all the h11=3 ones have.
-- make the list {#vertices, #facets, tally of values}
R = ZZ[a,b,c]
DB3 = StringTorics#"auxiliary files" | "cy3-h11-3.dbm"
(Qs, Xs) = readCYDatabase(DB3, Ring => R);
for k in keys Qs list (
    Q := Qs#k;
    P := polar Q;
    A := transpose matrix vertices Q;
    B := matrix vertices P;
    {# vertices Q, # vertices P, tally flatten entries (B*A)}
    )

///

///
  Key
    (polytope, ReflexivePolytope, String)
    (polytope, ReflexivePolytope)
  Headline
  Usage
  Inputs
  Outputs
  Consequences
  Description
    Text
    Example
  Caveat
  SeeAlso
///




-- This one is still a mess! (April 2025)
-- Problems: isProjective V -- takes how long?!
--           generateTriangulations is strange and hard to use?
///
  Key
    "example: generating some triangulations"
  Headline
    example of finding triangulations
  Description
    Text
      Let's start with one that we can compute with topcom all of the
      triangulations, say at h11=5.
    Example
      tope = KSEntry "4 10  M:38 10 N:10 7 H:5,33 [-56] id:6
        1   1   1   0   1  -2  -1   0   1   1
        0   2   0   0  -1   2  -3   4  -1   2
        0   0   2   0  -1  -2   1   0   3   2
        0   0   0   1  -1   1  -1   1  -1   0
        "
      Q = reflexivePolytope tope
      Ts = findAllFRSTs Q; 
      assert(#Ts == 9) -- 9 of these triangulations
      Vs = for t in Ts list normalToricVariety(rays Q, t);
      Vs/isWellDefined -- all is good
      Vs/isComplete
      Vs/isProjective
      findAllCYs Q -- all are equivalent?? looks like it.
      for t in Ts list restrictTriangulation(2, Q, t)
      assert(# unique oo == 1)-- yes, only one of them!
    Text
      What about generateTriangulations?? 
    Example
      A = transpose matrix latticePoints Q
      T's = generateTriangulations A
      #T's -- 112
      stars = select(T's, t -> isStar t)
      #stars == 9
      newset = set(stars/max/(t -> (t/(t0 -> drop(t0, -1)))))
      oldset = set Ts
      oldset == newset -- yes!
    Text
      We start with a reflexive polytope that has many triangulations.  We want to find,
      say, 100 of these.
    Example
      tope = KSEntry "4 9  M:13 9 N:23 10 H:20,11 [18] id:6
        1    0    0    0    0   -1   -1    0    2
        0    1    0    0   -1    2    1   -2    0
        0    0    1    0    1    0    1   -1   -1
        0    0    0    1    1   -1   -1    1   -1
        "
      Q = reflexivePolytope tope
      tri = findOneFRST Q
      V = normalToricVariety(rays Q, tri)
      isWellDefined V
      isComplete V
      elapsedTime isProjective V
      A = transpose matrix latticePoints Q
      faceDimensions Q -- this should match latticePoints...
      (pts, tri) = regularStarTriangulation(2, polytope Q)
      #pts
      pts == rays Q -- true!! why?
      V = normalToricVariety(rays Q, tri)
      time assert isWellDefined V -- not cheap at h11=20... (8 sec)
      isComplete V
      time assert isProjective V -- takes some time: 
      tri1 = triangulation(transpose matrix rays Q, tri)
      isFine tri1
      isRegularTriangulation tri1 -- code in Topcom crashes...
      isRegularTriangulation(tri1, Strategy => Topcom)      
      first1 = regularFineTriangulation A
      tris = generateTriangulations(first1, Limit => 1000); -- hmm, gives 15...
      stars = select(tris, isStar)
      V = normalToricVariety(rays Q, max tris#0)
      isWellDefined V -- not a good sign...
      generateTriangulations(A, Limit => 100) -- hmm, gives 102...
      -- recall, these will be fine
      isFavorable Q -- not favorable
      generateTriangulations(A, Homogenize => false, Limit => 10) -- hmm, gives 15...
      for i from 0 to #latticePoints Q - 1 list faceDimension(Q, i)
      #rays Q === #latticePoints Q - 3
      sort vertices Q == sort verts
      #rays Q
  SeeAlso
///



///
  --Some tests of ReflexivePolytopes stuff
restart
needsPackage "StringTorics"
  -- need to be in StringTorics package currently for this:
  topes = value get "topes-h11-5";
  #topes
  Q = reflexivePolytope topes#2000
  vertices Q
  rays Q
  netList annotatedFaces Q
  findAllFRSTs Q
  findAllFRVTs Q
  partitionFRSTsByDFaceEquivalence(2, Q)
///


-*
o120 = {0 => (dump, ReflexivePolytope)                                     }
       {1 => (rays, ReflexivePolytope)                                     }
       {4 => (label, ReflexivePolytope)                                    }
       {5 => (addToCYDatabase, String, ReflexivePolytope)                  }
       {11 => (vertices, ReflexivePolytope)                                }
       {12 => (latticePoints, ReflexivePolytope)                           }
       {13 => (faceDimensions, ReflexivePolytope)                          }
       {14 => (faceDimension, ReflexivePolytope, ZZ)                       }
       {15 => (dim, ReflexivePolytope)                                     }
       {16 => (polytope, ReflexivePolytope, String)                        }
       {17 => (polytope, ReflexivePolytope)                                }
       {18 => (polar, ReflexivePolytope)                                   }
       {19 => (annotatedFaces, ReflexivePolytope)                          }
       {20 => (findTwoFaceInteriorDivisors, ReflexivePolytope)             }
       {21 => (degrees, ReflexivePolytope)                                 }
       {22 => (basisIndices, ReflexivePolytope)                            }
       {23 => (isFavorable, ReflexivePolytope)                             }
       {24 => (hh, Sequence, ReflexivePolytope)                            }
       {25 => (automorphisms, ReflexivePolytope)                           }
       {26 => (automorphismsAsPermutations, ReflexivePolytope)             }
       {29 => (findAllFRSTs, ReflexivePolytope)                            }
       {30 => (findAllFRVTs, ReflexivePolytope)                            }
       {31 => (findOneFRST, ReflexivePolytope)                             }
       {32 => (restrictTriangulation, ZZ, ReflexivePolytope, List)         }
       {33 => (partitionFRSTsByDFaceEquivalence, ZZ, ReflexivePolytope)    }

       {2 => (calabiYau, ReflexivePolytope, List)                          }
       {3 => (makeCY, ReflexivePolytope)                                   }
       {34 => (makeCYs, ReflexivePolytope)                                 }
       {35 => (findAllCYs, ReflexivePolytope)                              }
       {27 => (isTriangulationOfPolytope, ReflexivePolytope, List)         }
       {28 => (isTriangulationOfPolytope, ReflexivePolytope, Triangulation)}
       {6 => (calabiYau, Database, ReflexivePolytope, Sequence)            }
       {7 => (calabiYau, String, ReflexivePolytope, Sequence)              }

       {8 => (expression, ReflexivePolytope)                               }
       {9 => (describe, ReflexivePolytope)                                 }
       {10 => (net, ReflexivePolytope)                                     }
*-       

-- TODO? change ReflexivePolytope, CYPolytope to CanonicalPolytope?

doc ///
  Key
    CYPolytope
  Headline
    data for a reflexive polytope
  Description
    Text
      This type encapsulates the data in a reflexive polytope.  In a toric variety setting,
      you should think of this polytope as being in the "N" lattice.  An object of this
      type can contain cached information, which is useful when constructing Calabi-Yau varieties
      from this polytope (usually as hypersurfaces or complete intersections in associated
      toric varieties, see @TO "creating and using Batyrev Calabi-Yau hypersurfaces"@.
    Text
      A {\tt CYPolytope} can be constructed from vertices of a reflexive polytope.
    Text
      For example, let's start with a dimension 3 reflexive polytope: the cube.
      We use @TO cyPolytope@ to create the corresponding Macaulay2 object.
    Example
      verts = {
          {-1, -1, -1}, {1, -1, -1}, {-1, 1, -1}, {1, 1, -1},
          {-1, -1, 1}, {1, -1, 1}, {-1, 1, 1}, {1, 1, 1}}
      Q = cyPolytope verts
      dim Q
    Text
      Given a {\tt CYPolytope}, the method {\tt rays} returns a list of the boundary lattice points
      not in facets.  This might seem like a peculiar definition, but we often consider a triangulation of
      this point set (e.g. of the reflexive polytope), and then consider fans whose cones are the cones over
      the faces in this triangulation.  The rays in this fan are precisely the output of {\tt rays}.
      Each lattice point is contained in some minimal face of the polytope.
      {\tt faceDimensions} gives the list of the dimensions of this minimal face, over all "rays" of $Q$.
    Example
      rays Q
      faceDimensions Q
      tally oo
    Text
      Note that there are 8 vertices, and 12 lattice points in edges.
    Text
      We can obtain the polyhedron (as an object from the @TO Polyhedra@ package).
    Example
      P2 = polytope Q
      isReflexive P2
      vertices P2
      matrix {latticePoints P2}
      entries transpose oo
      latticePoints Q
    Text
      Notice that latticePoints of the {\tt Polyhedra} object, {\tt P2} are in a different order
      than the lattice points from the {\tt CYPolytope} $Q$  All indices for a CYPolytope
      object (faces, maximal cones, etc) {\it all} refer to the order of rays/lattice points from $Q$.
  SeeAlso
      CalabiYauInToric
      cyPolytope
///

doc ///
  Key
    "facilities available for working with triangulations"
  Headline
    facilities available for working with triangulations
  Description
    Text
      In this introduction, we consider triangulations of the following square
      in the plane.
    Example
      square = transpose matrix{{1,1},{-1,1},{-1,-1},{1,-1}}
      regularFineTriangulation square
      assert(# allTriangulations square == 2)
    Text
      Now consider all of the lattice points of the square.
    Example
      P = convexHull square
      LP = latticePointList P
      sq9 = transpose matrix LP
    Text
      We could have entered sq9 by hand as so:
    Example
      sq9 = matrix {{-1, -1, 1, 1, -1, 0, 0, 1, 0},
                    {-1, 1, -1, 1, 0, -1, 1, 0, 0}}
    Text
      We first show some functions from Topcom that are useful.
    Example
      t1 = regularFineTriangulation sq9
      regularTriangulationWeights t1
      fineStarTriangulation(sq9, max t1)
      delaunaySubdivision sq9 -- not a triangulation (4 squares).
      orientedCircuits sq9 -- many of these are not useful when considering only fine triangulations.
    Text
      Let's generate all of the triangulations of the square.
      Really, we want all triangulations which are fine (involve all the lattice points)
      and are star (involve the origin), and are regular.
    Example
      regularFineStarTriangulation sq9 -- leaves out 8, the index of the origin in sq9.
      Ts = allTriangulations sq9;
      #Ts
      Ts = Ts/max;
      # select(Ts, t -> isFine(sq9,t))
      # select(Ts, t -> isStar(sq9,t))
      # select(Ts, t -> isStar(sq9,t) and isFine(sq9,t))
      # select(Ts, t -> isFine(sq9,t) and isRegularTriangulation(sq9,t))
    Text
      Regular triangulations and subdivisions can be computed.
      In this example, we take the first 5 fine triangulations found above,
      find weights (they are all regular triangulations) giving these triangulations,
      then reconstruct the triangulation using @TO regularSubdivision@.
      These are the same as the triangulations we started with.
    Example
      fineT = take(select(Ts, isFine_sq9), 5)
      wts = for t in fineT list regularTriangulationWeights(sq9, t)
      fineT2 = for w in wts list regularSubdivision(sq9, matrix{w})
      fineT == fineT2
    Text
      We might want to check that these are indeed triangulations.
      I am not completely convinced that @TO topcomIsTriangulation@ always gives a
      correct answer, so we also need to implement an alternative function.
    Example
      starT = first select(Ts, t -> isStar(sq9,t))
      topcomIsTriangulation(sq9, starT)
      notSq9 = matrix {{-1, -1, 1, 1, -1, 0, 0, 2, 0},
                    {-1, 1, -1, 1, 0, -1, 1, 0, 0}}
      topcomIsTriangulation(notSq9, starT)
      isWellDefined triangulation(sq9, starT)
      isWellDefined triangulation(notSq9, starT)
    Text
      All regular triangulations fit into a polytope, whose vertices are the
      GKZ volume vectors (for each lattice point, consider the sum of the volumes
      of the simplices containing the point as a vertex).  This gives a vector in
      $\Z^d$, where $d$ is the number of lattice points, which is computed by the method
      @TO volumeVector@.
    Example
      volume convexHull sq9
      tri = fineT_0
      for f in tri list volume convexHull(sq9_f)
      sum oo == volume convexHull sq9
      volumeVector(sq9, tri)
      volumeVector(sq9, starT)
    Text
      Sometimes we want to generate only some of the triangulations, as there can be
      a huge number of them.  Unfortunately, the topcom functions do not allow this
      functionality.  Instead, use @TO generateTriangulations@.  Note that this function
      only generates fine triangulations.
    Example
      T4 = generateTriangulations(sq9, Limit => 100);
      T3 = select(Ts, t -> isFine(sq9,t));
      assert(set (T4/max) === set T3)
  SeeAlso
    generateTriangulations
    "Topcom::allTriangulations"
///

doc ///
  Key
    (isReflexive, ReflexivePolytope)
  Headline
    whether a reflexive polytope really is reflexive
  Usage
    isReflexive Q
  Inputs
    Q:ReflexivePolytope
  Outputs
    :Boolean
      whether the convex hull of {\tt vertices Q} is a reflexive polytope, whose vertices are exactly {\tt vertices Q}
  Description
    Text
      This checks that the convex hull of the vertices is full dimensional, contains the origin in
      its interior, and that its polar dual is a lattice polytope; and that each element of
      {\tt vertices Q} is a vertex.  The polar vertices are computed from {\tt vertices Q}
      (ignoring any polar vertices stored in {\tt Q}), and the result is checked in exact
      integer arithmetic.  No lattice points are computed, the @TO "Polyhedra::Polyhedra"@
      package is not used, and the cache of {\tt Q} is not changed.
    Example
      Q = reflexivePolytope {{1, 0}, {0, 1}, {-1, -1}}
      isReflexive Q
    Text
      The constructor taking both vertex lists only checks the shapes of its input, so it can make
      an object which is not reflexive.
    Example
      Q1 = reflexivePolytope({{2, 0}, {0, 2}, {-2, -2}}, {{-1, -1}, {2, -1}, {-1, 2}});
      isReflexive Q1
    Text
      @TO (isWellDefined, ReflexivePolytope)@ checks more: also the polar vertices stored in
      {\tt Q} (if any), and the other input data.
  SeeAlso
    (isWellDefined, ReflexivePolytope)
    reflexivePolytope
    (reflexivePolytope, List, List)
///

doc ///
  Key
    (isWellDefined, ReflexivePolytope)
    (isWellDefined, ReflexivePolytope, Symbol)
    CachedData
  Headline
    whether a reflexive polytope is correctly defined
  Usage
    isWellDefined Q
    isWellDefined(Q, CachedData)
  Inputs
    Q:ReflexivePolytope
  Outputs
    :Boolean
      whether the data of {\tt Q} is correct
  Description
    Text
      {\tt isWellDefined Q} checks the input data of {\tt Q}: that {\tt Q} has exactly the keys
      {\tt "vertices"} and {\tt "id"} (besides its cache), that the id is an integer, and that
      {\tt vertices Q} is the list of vertices of a full dimensional reflexive polytope.
      If the vertices of the polar polytope are known (e.g. because {\tt Q} was made with
      {\tt reflexivePolytope(V, W)}, or from a Kreuzer-Skarke entry by @TO (reflexivePolytope, KSEntry)@), it also checks that
      these are exactly the vertices of the polar.  All checks are done in exact integer arithmetic.

      {\tt isWellDefined(Q, CachedData)} also checks the data that has been computed and cached
      in {\tt Q}, such as the lattice points and the face dimensions, e.g. after reading {\tt Q}
      from a database.  For now only the face data (@TO (latticePoints, ReflexivePolytope)@,
      @TO (faceDimensions, ReflexivePolytope)@, @TO (annotatedFaces, ReflexivePolytope)@, and the
      polar vertices) is checked; other cached data is not.

      Neither one changes the cache of {\tt Q}.  If {\tt debugLevel > 0}, the reason is printed
      when the answer is false.
    Example
      verts = {{-1, -1, -1, 1}, {-1, -1, -1, 0}, {-1, -1, 0, 0}, {-1, 0, -1, 0},
          {0, -1, -1, 0}, {0, 0, -1, 1}, {1, 1, 2, -1}}
      Q = reflexivePolytope verts
      isWellDefined Q
      W = vertices polar Q
    Text
      Here one vertex of the polar is missing.
    Example
      Q1 = reflexivePolytope(verts, drop(W, 1))
      isWellDefined Q1
      debugLevel = 1
      isWellDefined Q1
      debugLevel = 0
    Text
      Cached data is only checked when {\tt CachedData} is given.
    Example
      latticePoints Q;
      Q.cache#"faceDimensions" = reverse Q.cache#"faceDimensions";
      isWellDefined Q
      isWellDefined(Q, CachedData)
  Caveat
    With CachedData, the check computes the lattice points of the polytope and of its polar,
    which can take some time when there are many of them.  Without it, no lattice points are computed.
  SeeAlso
    reflexivePolytope
    (isReflexive, ReflexivePolytope)
    (dump, ReflexivePolytope)
///
