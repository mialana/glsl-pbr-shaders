# Physically-Based Shaders Part II: Environment Maps
======================

**University of Pennsylvania, CIS 561: Advanced Computer Graphics, Homework 7**

Overview
------------
You will take what you learned in part I of this physically-based shader assignment and
combine it with the pre-computation of irradiance applied to the plastic-metallic BRDF.
Recall that the overall formula for this BSDF is 
f(ωₒ, ωᵢ) = k_D * f_Lambert(ωₒ, ωᵢ) + k_S * f_Cook-Torrance(ωₒ, ωᵢ)

Here are some example screenshots of what your implementation should look like with varying amounts of roughness and metallicness:

![png](defaultAttribs.png)

![png](fullMetal0Rough.png) ![png](fullMetal25Rough.png)

![png](fullMetal50Rough.png) ![png](fullMetal75Rough.png)

![png](fullMetalFullRough.png)

The Light Transport Equation
--------------
#### L<sub>o</sub>(p, &#969;<sub>o</sub>) = L<sub>e</sub>(p, &#969;<sub>o</sub>) + &#8747;<sub><sub>S</sub></sub> f(p, &#969;<sub>o</sub>, &#969;<sub>i</sub>) L<sub>i</sub>(p, &#969;<sub>i</sub>) V(p', p) |dot(&#969;<sub>i</sub>, N)| _d_&#969;<sub>i</sub>

* __L<sub>o</sub>__ is the light that exits point _p_ along ray &#969;<sub>o</sub>.
* __L<sub>e</sub>__ is the light inherently emitted by the surface at point _p_
along ray &#969;<sub>o</sub>.
* __&#8747;<sub><sub>S</sub></sub>__ is the integral over the sphere of ray
directions from which light can reach point _p_. &#969;<sub>o</sub> and
&#969;<sub>i</sub> are within this domain.
* __f__ is the Bidirectional Scattering Distribution Function of the material at
point _p_, which evaluates the proportion of energy received from
&#969;<sub>i</sub> at point _p_ that is reflected along &#969;<sub>o</sub>.
* __L<sub>i</sub>__ is the light energy that reaches point _p_ from the ray
&#969;<sub>i</sub>. This is the recursive term of the LTE.
* __V__ is a simple visibility test that determines if the surface point _p_' from
which &#969;<sub>i</sub> originates is visible to _p_. It returns 1 if there is
no obstruction, and 0 is there is something between _p_ and _p_'. This is really
only included in the LTE when one generates &#969;<sub>i</sub> by randomly
choosing a point of origin in the scene rather than generating a ray and finding
its intersection with the scene.
* The __absolute-value dot product__ term accounts for Lambert's Law of Cosines.

Downloading texture and scene files
-----------------------------------
In order to save space in your repository, we have uploaded a `.zip` file to Canvas
containing the environment map `.hdr` files and `.json` scene files you can load into
your program. Download this `.zip` and extract its contents into the same folder your `.pro`
is in. We have also added a `.gitignore` that will ignore these folders when you push your
code to Github. Make sure, then, that you explicitly `git add` any custom scene files you
write as part of your extra credit.

Updating this README (5 points)
-------------
Make sure that you fill out this `README.md` file with your name and PennKey,
along with your example screenshots. For this assignment, you should take screenshots of your OpenGL window with the following configurations:
- 0% metallic, 0% rough, RBG = 1 1 1
- 100% metallic, 0% rough, RGB = 1 1 1
- 100% metallic, 25% rough, RGB = 1 1 1
- cerberus.json, with a camera angle that shows the model in profile

Where to write code
-----------------
All code written for this point-light based PBR shader will be implemented in three different `.glsl` files:
- `pbr.frag.glsl` (same name as last assignment, different code)
- `diffuseConvolution.frag.glsl`
- `glossyConvolution.frag.glsl`

A useful resource
-----------------
While we are implementing the paper [Real Shading in Unreal 4](http://blog.selfshadow.com/publications/s2013-shading-course/karis/s2013_pbs_epic_notes_v2.pdf), you can find an excellent in-depth tutorial on its implementation on LearnOpenGL.org. For this assignment, you will want to refer to the following two articles:
- [Diffuse irradiance with image-based lighting](https://learnopengl.com/PBR/IBL/Diffuse-irradiance)
- [Specular image-based lighting](https://learnopengl.com/PBR/IBL/Specular-IBL)

Shader variable terminology (10 points)
----------------------------
While you are encouraged to refer to the articles on LearnOpenGL.org linked above, we want to make sure
that you are doing more than simply copying the code listed there. As such, you must assign specific names to variables that serve particular purposes, as the code linked above uses different names:
- Name: `wo` | Purpose: The ray traveling from the point being shaded to the camera
- Name: `wi` | Purpose: The ray traveling from the point being shaded to the source of irradiance
- Name: `wh` | Purpose: The microfacet surface normal one would use to reflect `wo` in the direction of `wi`.
- Name: `R` | Purpose: The innate material color used in the Fresnel reflectance function

Please make sure to use this terminology in all three `.glsl` files where appropriate.

Diffuse Irradiance precomputation (25 points)
--------------
Implement the `main` function of `diffuseConvolution.frag.glsl` so that it takes samples of
`u_EnvironmentMap` across the set of directions within the hemisphere aligned with the input surface
normal. Please carefully read the comments in this shader file in order to determine what the surface
normal is in the context of this shader.

When you have implemented the diffuse irradiance map, you can view it as your scene's background by
modifying the code in `MyGL::renderEnvironmentMap()`. Below are two examples of what you should see
(excluding the appearance of the sphere, as you have not yet implemented the PBR shader).

Default environment map:

![png](diffuseIrradianceAtelier.png)

Fireplace environment map:

![png](diffuseIrradianceFireplace.png)


Diffuse irradiance in the PBR shader (5 points)
----------
Now that you have your diffuse `Li` term, you can implement one portion of `pbr.frag.glsl`.
Using the surface normal direction in the shader, sample the diffuse irradiance cubemap
(`u_DiffuseIrradianceMap`) and combine it with your material's albedo. If you set this as your
output color, and set your material properties to the ones shown below, you should be able to
match these screenshots (also, don't forget to apply the Reinhard operator and gamma correction):

Default environment map:

![png](diffuseMaterialAtelier.png)

Fireplace environment map:

![png](diffuseMaterialFireplace.png)

Fireplace environment map (viewed from another angle):

![png](diffuseMaterialFireplaceBack.png)

Glossy Irradiance precomputation (30 points)
----------
Implement the `main` function of `glossyConvolution.frag.glsl` so that it takes samples of
`u_EnvironmentMap` via importance sampling based on the GGX normal distribution function. Please carefully read the comments in this shader file in order to determine how you should orient the
glossy BRDF lobe you'll be importance sampling.

When you have implemented the glossy irradiance map, you can view it as your scene's background by
modifying the code in `MyGL::renderEnvironmentMap()`, and uncommenting the invocation of `textureLod` in `envMap.frag.glsl`. Below are two examples of what you should see
(excluding the appearance of the sphere, as you have not yet implemented the other portion of the PBR shader).

Default environment map:

![png](glossyIrradianceAtelier.png)

Panorama environment map:

![png](glossyIrradiancePanorama.png)

Glossy irradiance in the PBR shader (15 points)
----------------
Now that you have your glossy `Li` term, you can implement the other portion of `pbr.frag.glsl`.
You must compute the following attributes of your Cook-Torrance BRDF:
- Fresnel term using the Schlick approximation
- The combined D and G terms by sampling `u_BRDFLookupTexture` based on the `absdot` term and `roughness`.

Then, use `wi` to sample `u_GlossyIrradianceMap` using `textureLod`, along with `roughness` to determine
the mip level.

You must also compute `kD` based on your `kS` term, and multiply it with your diffuse component.

If you combine your diffuse and glossy colors into your output, and set your material properties to the ones shown below, you should be able to match the screenshots shown in the very beginning of these instructions.

Normal mapping and displacement mapping (10 points)
------------------
Modify `pbr.frag.glsl` and `pbr.vert.glsl` to do the following:
- Alter `N` to align with the direction given by `u_NormalMap` when `u_UseNormalMap` is true
- Alter `displacedPos` so that it is displaced along the surface normal by `u_DisplacementMagnitude` times a scalar obtained from `u_DisplacementMap` when `u_UseDisplacementMap` is true. 

Extra credit (15 points maximum)
-----------
Create your own custom JSON scenes and load them into your project. Create texture maps for as many material attributes as you can for more interesting surface appearance. The more interesting and numerous your scenes are, the more points you'll receive. You'll also have created excellent material for your
demo reel in the process!

Submitting your project
--------------
Along with your project code, make sure that you fill out this `README.md` file
with your name and PennKey, along with your test renders.

Rather than uploading a zip file to Canvas, you will simply submit a link to
the committed version of your code you wish us to grade. If you click on the
__Commits__ tab of your repository on Github, you will be brought to a list of
commits you've made. Simply click on the one you wish for us to grade, then copy
and paste the URL of the page into the Canvas submission form.

# Physically-Based Shaders Part I: Point Lights
======================

**University of Pennsylvania, CIS 561: Advanced Computer Graphics, Homework 6**

### Results:

Pennkey: liuamy05

#### HW6
Demo Render 1:
![demo](Demo1.png)

Demo Render 2:
![demo](Demo2.png)

Demo Render 3:
![demo](Demo3.png)

Extra Credit Material 1 - Marble:
![demo](Marble.png)

Extra Credit Material 2 - Wood:
![demo](Wood.png)

Overview
------------
You will implement an OpenGL shader that computes an approximation of the Light Transport Integral. The material model you will use is a microfacet BSDF that can represent some value on the scale of of plasticness to metallicness, and some level of surface roughness. For this assignment, we will assume the only light sources in the scene are point lights, in order to greatly simplify our computations. Recall that the overall formula for this BSDF is

```math
f(\omega_o, \omega_i) = k_D f_{\mathrm{Lambert}}( \omega_o, \omega_i) + k_S f_{\mathrm{Cook-Torrance}}(\omega_o, \omega_i)
```

Here are some example screenshots of what your implementation should look like with varying amounts of roughness and metallicness:

![png](default.png)

![png](fullPlastic.png) ![png](fullMetal.png)

![png](lowRough.png) ![png](highRough.png)

The Light Transport Equation
--------------
#### L<sub>o</sub>(p, &#969;<sub>o</sub>) = L<sub>e</sub>(p, &#969;<sub>o</sub>) + &#8747;<sub><sub>S</sub></sub> f(p, &#969;<sub>o</sub>, &#969;<sub>i</sub>) L<sub>i</sub>(p, &#969;<sub>i</sub>) V(p', p) |dot(&#969;<sub>i</sub>, N)| _d_&#969;<sub>i</sub>

* __L<sub>o</sub>__ is the light that exits point _p_ along ray &#969;<sub>o</sub>.
* __L<sub>e</sub>__ is the light inherently emitted by the surface at point _p_
along ray &#969;<sub>o</sub>.
* __&#8747;<sub><sub>S</sub></sub>__ is the integral over the sphere of ray
directions from which light can reach point _p_. &#969;<sub>o</sub> and
&#969;<sub>i</sub> are within this domain.
* __f__ is the Bidirectional Scattering Distribution Function of the material at
point _p_, which evaluates the proportion of energy received from
&#969;<sub>i</sub> at point _p_ that is reflected along &#969;<sub>o</sub>.
* __L<sub>i</sub>__ is the light energy that reaches point _p_ from the ray
&#969;<sub>i</sub>. This is the recursive term of the LTE.
* __V__ is a simple visibility test that determines if the surface point _p_' from
which &#969;<sub>i</sub> originates is visible to _p_. It returns 1 if there is
no obstruction, and 0 is there is something between _p_ and _p_'. This is really
only included in the LTE when one generates &#969;<sub>i</sub> by randomly
choosing a point of origin in the scene rather than generating a ray and finding
its intersection with the scene.
* The __absolute-value dot product__ term accounts for Lambert's Law of Cosines.

Updating this README (5 points)
-------------
Make sure that you fill out this `README.md` file with your name and PennKey,
along with your example screenshots. For this assignment, you should take screenshots of your OpenGL window with the following configurations:
- 0% metallic, 50% rough, RGB = 0 1 0
- 100% metallic, 50% rough, RGB = 0.5 0.5 1
- 50% metallic, 25% rough, RGB = 0.5 0 0

Where to write code
-----------------
All code written for this point-light based PBR shader will be implemented in `pbr.frag.glsl`. When we move to environment map lighting next week, we will also write some C++ code.

Point light intensity falloff (5 points)
--------------
The intensity of each point light's irradiance should be inversely proportional to the squared distance between that light and the point illuminated by it. We have provided the base radiance of each point light in the `light_col` array. You must take each of these values and attenuate them based on distance.

Cook-Torrance BRDF (55 points)
----------
The portion of this BSDF that deals with glossy reflection is the Cook-Torrance BRDF. Recall that this BRDF's formulation is
```math
f_s(\omega_o, \omega_i) = \frac{DFG}{4(\omega_o \cdot n)(\omega_i \cdot n)}
```
You must compute its value for each of the light sources in the provided scene (i.e. for each incoming light ray). Refer to the formulas provided in the PBR Shaders lecture slides for the D, F, and G terms.

Lambertian BRDF (20 points)
----------
The portion of this BSDF that deals with diffuse reflection is the Lambertian BRDF. You must compute its value for each of the incoming light rays in the scene.

Diffuse and Glossy Coefficients (10 points)
----------------
You must attenuate the Cook-Torrance and Lambertian BSDF components such that they sum up to a value less than or equal to 1. This ensures that the BSDF is energy-conserving, and is thus physically correct.

Recall that
```math
k_S = F
```
and that
```math
k_D = (1 - Metallic) \times (1 - k_S)
```

Ambient light (5 points)
-------------
We will introduce a small amount of ambient light (intensity = 0.03 * ambient occlusion * albedo). Make sure you factor this into your renders if you want to match the example renders.

Color space remapping and gamma correction (5 points)
------------
Since we will be working in HDR (linear) color space, you will need to remap your color back to sRGB values before outputting them. To do this, first apply the Reinhard operator to your Lo term, followed by gamma correction with an exponent of `(1 / 2.2)`.

Extra credit (20 points maximum)
-----------
Implement 3D noise functions (e.g. the ones we discussed in CIS 460) in your shader that modify surface material attributes in order to provide more interesting variation across your surfaces. For example, you might make your surface look like rusted metal by applying "rust" patches with FBM, whose Metallicness is lower and whose Roughness is higher than the surrounding areas. This is just one example, there are all sorts of ways you could procedurally material your sphere.

The more interesting your surface appearance, the more points you will receive. You can also implement multiple, simpler procedural materials to receive more credit.

Submitting your project
--------------
Along with your project code, make sure that you fill out this `README.md` file
with your name and PennKey, along with your test renders.

Rather than uploading a zip file to Canvas, you will simply submit a link to
the committed version of your code you wish us to grade. If you click on the
__Commits__ tab of your repository on Github, you will be brought to a list of
commits you've made. Simply click on the one you wish for us to grade, then copy
and paste the URL of the page into the Canvas submission form.
