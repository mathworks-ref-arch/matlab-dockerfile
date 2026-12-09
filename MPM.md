# MATLAB Package Manager

Use MATLAB® Package Manager (`mpm`) to install MATLAB, Simulink®, and other MathWorks® products or support packages from the operating system command line.

To get `mpm` for Linux, Windows, or macOS, see [Get MATLAB Package Manager](https://www.mathworks.com/help/install/ug/get-mpm-os-command-line.html).

For information on using `mpm`, see these command reference pages:
| Command | Description |
| ------ | ----------- |
[`mpm install`](https://www.mathworks.com/help/install/ug/mpminstall.html) | Install products and support packages
[`mpm download`](https://www.mathworks.com/help/install/ug/mpmdownload.html) | Download products and support packages
[`mpm install-doc`](https://www.mathworks.com/help/install/ug/mpminstalldoc.html) | Install documentation
[`mpm --help`](https://www.mathworks.com/help/install/ug/mpmhelp.html) | Get help using MATLAB Package Manager
[`mpm --version`](https://www.mathworks.com/help/install/ug/mpmversion.html) | Get MATLAB Package Manager version information

For information on using `mpm` in the MATLAB Dockerfile, see [Create a MATLAB Container Image](https://github.com/mathworks-ref-arch/matlab-dockerfile/blob/main/README.md).

## Feedback and Support

If you encounter a technical issue or have an enhancement request, create an issue [here](https://github.com/mathworks-ref-arch/matlab-dockerfile/issues).

## Changelog

### 2026.10 - December 9, 2026
- **Added**: Create an input file from downloaded product files using `mpm create-input-file`. The source can be a folder created by `mpm download` or a mounted ISO image. The generated input file lists the products and support packages in the source folder so you can pass it to `mpm install` without editing it. This command does not require an internet connection.

### 2026.9 - November 11, 2026
- **Added**: Install MATLAB Runtime by specifying `--products=MATLAB_Runtime` and `--release` with `mpm install`. `MATLAB_Runtime` must be the only product in the `--products` list. You can also use the `--destination`, `--no-gpu`, and `--no-jre` options.
- **Added**: Specify a local installation source in an input file by using the `source` option. This option applies to `mpm install` only.
- **Changed**: Input files on GitHub now use hyphens instead of underscores. For example, `mpm_input_r2026b.txt` is now `mpm-input-r2026b.txt`. Any script, CI pipeline or Dockerfile that downloads input files by their old URL or name must switch to the new hyphenated name.

### 2026.8 - October 15, 2026
- **Changed**: Internal improvements and bug fixes.

### 2026.7.1 - October 1, 2026
- **Changed**: Internal improvements and bug fixes.

### 2026.7 - September 17, 2026
- **Added**: Download and install a prerelease by specifying `--release` as `R20XXyPrerelease` or `R20XXyPrereleaseUn` when a prerelease is available.

### 2026.6 - August 26, 2026
- **Added**: Support for installing support packages with third-party dependecies from Artifactory in offline environments using the `--repo-config` option of `mpm install`. Previously, only online installs were supported.

### 2026.5.1 - August 6, 2026
- **Changed**: Internal improvements and bug fixes. 

### 2026.5 - July 22, 2026
- **Added**: Install support packages to a custom folder using the `--support-package-destination` option of `mpm install`.
- **Added**: Progress indicator on the command line during download and install.
- **Added**: Version availablity check with `mpm --version`. If a new version of `mpm` is avilable, the output includes an update notification and a download link.

### 2026.4 - May 27, 2026
- **Added**: Use `mpm list` to display all products installed in a specified MATLAB root folder.

### 2026.3 - April 1, 2026
- **Added**: Download and install support packages that require accepting vendor license agreements using the `--accept-vendor-licenses` option of `mpm download` and `mpm install`. The following support packages are now supported with this option:
    - Image Acquisition Toolbox™ Support Package for GenICam™ Interface
    - Image Acquisition Toolbox Support Package for GigE Vision® Hardware
    - MATLAB Support Package for IP Cameras
    - MATLAB Support Package for Parrot® Drones
    - MATLAB Support Package for Ryze™ Tello Drones
    - Simulink Coder™ Support Package for BBC micro:bit

### 2026.2 - March 4, 2026
- **Added**: Install support packages from an Artifactory repository using the `--repo-config` option of `mpm install`. Previously, only products were supported. For more details, see [Configure Installation from Artifactory Repository](https://www.mathworks.com/help/install/ug/configure-installation-from-artifactory-repository.html).

  > **Limitation:** In offline environments, `mpm` is unable to install support packages containing third-party packages from Artifactory. During installation, `mpm` attempts to download the third-party packages from vendor sites instead of retrieving them from Artifactory. If the vendor sites are unreachable, `mpm` issues an error. To install support packages containing third-party packages outside of Artifactory, see [Install Support Packages on Offline Computer](https://www.mathworks.com/help/install/ug/install-support-packages-on-offline-computer.html).

### 2026.1 - February 11, 2026
- **Added**: Install products from your organization's Artifactory repository using the `--repo-config` option of `mpm install`. For details on configuring an Artifactory repository to install MathWorks products, see [Configure Installation from Artifactory Repository](https://www.mathworks.com/help/install/ug/configure-installation-from-artifactory-repository.html).
- **Removed**: `mpm` is no longer available on Intel Mac platforms. The last version of `mpm` for Intel Macs is 2025.3. When you download the latest version of `mpm` on these platforms, you get 2025.3.

  The `--platforms=maci64` option of `mpm download` is also no longer available. This option enabled the download of products on Intel Mac platforms.

### 2025.3 - December 10, 2025
- **Deprecated**: Support for `mpm` on Intel Macs will be removed in a future release. `mpm` will continue to support Apple silicon Macs.

### 2025.2.1 - October 29, 2025
- **Fixed**: Updated Intel Mac `mpm` to include all 2025.2 quality and stability improvements addressed on other platforms. The latest `mpm` release for all platforms is now 2025.2.1.

### 2025.2 - October 15, 2025
- **Fixed**: Addressed issues to improve the quality and stability of `mpm`.
- **Removed**: `mpm` is no longer supported on Red Hat Enterprise Linux 7 (RHEL 7). The last version of `mpm` that supports RHEL 7 is 2025.1. To get earlier versions of `mpm`, [contact support](https://www.mathworks.com/support/contact_us.html).

> **Note:**
> `mpm` was not updated on Intel Macs for 2025.2. When you download the latest version of `mpm` on Intel Macs, you get 2025.1.

### 2025.1 - April 2, 2025
- **Added**: Use the `--no-deps` option of `mpm download` to download only the specified products and omit product dependencies. Specify this option when all required dependencies have already been downloaded or are currently installed.

### 2024.4 - December 11, 2024
- **Added**: Support for installing IEC Certification Kit, DO Qualification Kit, and Simulink Code Inspector from source files downloaded using the interactive product installer, as described in [Download Products Without Installing](https://www.mathworks.com/help/install/ug/download-without-installing.html). You must have a license for these products to download them.
- **Added**: When you download products using `mpm download`, the downloaded folder now includes platform-specific versions of `mpm` that you can use to install products on target computers.

### 2024.3 - October 2, 2024
- **Added**: Use the `--inputfile` option of `mpm download` to download products by specifying options in an input file. Using this file, you can select the products and support packages you want to download without having to enter them at the command line.
- **Added**: Use the `--platforms` option of `mpm download` to download products for multiple platforms. Previously, `mpm download` downloaded products only for the platform of the computer performing the download.

### 2024.2.2 - August 14, 2024
- **Security:** Patched CVE-2023-45853.

### 2024.2.1 - July 24, 2024
- **Fixed:** Resolved an issue that causes `mpm` to fail on some Linux distributions.

### 2024.2 - July 17, 2024
- **Added**: Use `mpm download` to download products and support packages without installing them.
- **Added**: Install support packages that were downloaded using `mpm download`.
- **Added**: Support for installing IEC Certification Kit, DO Qualification Kit, and Simulink Code Inspector from a mounted ISO image. For an example, see [Install Products from Mounted ISO Image](https://www.mathworks.com/help/install/ug/mpminstall.html#mw_3a3793a5-4576-464b-adf9-24c714709e6c).
- **Changed**: `mpm` now omits installing products that are already installed instead of issuing an error.

### 2024.1.1 - March 27, 2024
- **Added:** Specify the `--no-jre` option that allows you to skip installing the default Java Runtime Environment (JRE) used by MATLAB and set a custom JRE instead. For information on which JREs are supported, see [Versions of OpenJDK Compatible with MATLAB by Release](https://www.mathworks.com/support/requirements/openjdk.html) on the MathWorks website.
- **Changed:** Versioning changed from YYYY.MM.MINOR.MICRO to YYYY.MINOR.MICRO [Calendar Versioning](https://calver.org/).

### 2023.12.1 - December 14, 2023
- **Added:** Support for Windows
- **Added:** Support for macOS

### 2023.10.0.1 - October 26, 2023
- **Added:** Install hardware and software support packages.
- **Added:** Install required products automatically. For example, if you specify `--product Simulink`, then `mpm` installs both Simulink and the required product MATLAB.
- **Added:** Install products by specifying options in an input file.

### 2023.9 - September 13, 2023

- **Fixed:** Resolved an issue that prevented installation of R2023b.

### 2023.3 - March 23, 2023

- **Added:** Specify the `--no-gpu` option to prevent installation of GPU libraries when you install Parallel Computing Toolbox.
- **Changed:** Versioning changed from [Semantic Versioning](https://semver.org/) to [Calendar Versioning](https://calver.org/). 

### 0.8.0 - December 17, 2022

- **Added:** Install a specific MATLAB update level. For example, to download MATLAB R2022b Update 2, specify the `--release` option as `R2022bU2`.

### 0.7.0 - November 4, 2022

- **Added:** Foundation changes to support upcoming features.
- **Fixed:** Improved parsing for `--release` option.

### 0.6.0 - July 14, 2022

- **Added:** By default, MATLAB documentation and examples are not installed with MATLAB.
- **Added:** Use the `--doc` option to include documentation and examples with the MATLAB installation.
- **Added:** The `mpm` command now observes `TMPDIR` environment variable.
- **Fixed:** The `mpm` command no longer crashes at run time on RHEL7/UBI7.
- **Fixed:** Changed dropped packet behavior to improve download resilience in adverse network conditions.
- **Fixed:** Improved error message for installing into a MATLAB instance that does not match the specified release.

### 0.5.1 - February 14, 2022

- **Fixed:** Installing a toolbox into an existing MATLAB instance at any update level that is not the latest update level for that release no longer results in the installed products throwing an error when invoked.

### 0.5.0 - December 6, 2021

- **Added:** Initial release
