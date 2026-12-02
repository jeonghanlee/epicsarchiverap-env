# The path of `policies.py` from the template to a PV

The file `policies.py` decides the sampling and the stores of a process variable (PV) at the moment the PV is archived. This page explains which components run the file, where they find it and when a change of it applies.

## Which components run the file

| Component | When it runs `policies.py` |
| :--- | :--- |
| `mgmt` | For every archive request, to compute the policy of the PV; and to list the policies |
| `retrieval` | Only for a request that names a PV without type information, and only when the property `org.epics.archiverappliance.retrieval.SearchStoreForRetiredPvs` is `true`. The default is `false` |
| `engine`, `etl` | Never. They take the stores from the type information of each PV |

The type information is the record of a PV in the table `PVTypeInfo` of the configuration database. When `mgmt` archives a PV, it copies the stores, the sampling method, the sampling period and the control PV of the policy into that record.

## Where a component finds the file

A component looks for the file in this order and takes the first that is set:

1. The Java system property `ARCHAPPL_POLICIES`.
2. The environment variable `ARCHAPPL_POLICIES`.
3. The copy `/WEB-INF/classes/policies.py` inside the web application.

The installed `archappl.conf` sets the environment variable to `policies.py` in the installation directory `AA_INSTALL_LOCATION`, so an installed appliance uses that file.

## When a change applies

`mgmt` keeps the executed file for one minute. It reads a replaced file at the first archive request after that minute, without a restart. The list of policies is read from the file at every request.

A changed file reaches only the PVs that are archived afterwards. A PV that is archived already keeps the stores of its type information, as [The data journey of a file from STS to LTS](data-journey.md) describes.

`make install` copies the rendered `policies.py` of the checkout over the installed file, so an edit of the installed file is lost at the next install. A lasting change belongs in `site-template/policies.py.in` or in the store variables of `configure/CONFIG_SITE`, followed by `make conf.policies` and an install, as [Reinstall or upgrade an appliance](../install/reinstall.md) describes. [Storage tiers and the movement of data](storage-tiers.md) lists those variables.

The statements of this page come from `DefaultConfigService`, `ArchivePVState`, `DataRetrievalServlet` and `PBThreeTierETLPVLookup` of the selected source, from `site-template/archappl.conf.in` and from `configure/RULES_INSTALL`.
