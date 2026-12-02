local kap = import 'lib/kapitan.libjsonnet';
local inv = kap.inventory();
local params = inv.parameters.openshift4_authentication;

local policy = {
  apiVersion: 'admissionregistration.k8s.io/v1',
  kind: 'ValidatingAdmissionPolicy',
  metadata: {
    name: 'restrict-templateinstances-to-admin',
    annotations: {
      description:
        |||
          Workaround for CVE-2026-140094, privilege escalation via TemplateInstances.
          This policy restricts the creation and update of TemplateInstances to the system:admin user only.
        |||,
    },
  },
  spec: {
    failurePolicy: 'Fail',
    matchConstraints: {
      resourceRules: [
        {
          apiGroups: [
            'template.openshift.io',
          ],
          apiVersions: [
            'v1',
          ],
          operations: [
            'CREATE',
            'UPDATE',
          ],
          resources: [
            'templateinstances',
          ],
        },
      ],
    },
    validations: [
      {
        expression: "request.userInfo.username == 'system:admin'",
        message: 'TemplateInstances can only be created or updated by system:admin.',
        reason: 'Forbidden',
      },
    ],
  },
};

local policyBinding = {
  apiVersion: 'admissionregistration.k8s.io/v1',
  kind: 'ValidatingAdmissionPolicyBinding',
  metadata: {
    name: 'restrict-templateinstances-to-admin',
  },
  spec: {
    policyName: 'restrict-templateinstances-to-admin',
    validationActions: [
      'Deny',
    ],
  },
};

if params.restrictTemplateInstances then
  [ policy, policyBinding ]
else
  []
