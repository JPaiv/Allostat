CONTROLLER_GEN = go run sigs.k8s.io/controller-tools/cmd/controller-gen@v0.23.0
SETUP_ENVTEST  = go run sigs.k8s.io/controller-runtime/tools/setup-envtest@v0.25.3
# Kubernetes version of the API server that the tests start.
ENVTEST_K8S    = 1.37.0

# Name of the image that `make image` builds and config/manager runs.
IMAGE_NAME     = ghcr.io/jpaiv/allostat
IMAGE          = $(IMAGE_NAME):$(VERSION)

# Version of a release, for example v0.1.0.
VERSION       ?= dev
# Where `make install-file` writes.
DIST          ?= dist

.PHONY: generate test check example image install-file

# Write the deep copy code and the CRD files from the Go types.
generate:
	$(CONTROLLER_GEN) object paths=./api/...
	$(CONTROLLER_GEN) crd paths=./api/... output:crd:dir=config/crd
	$(CONTROLLER_GEN) rbac:roleName=allostat-coordinator paths=./internal/... output:rbac:dir=config/rbac

# Run all tests. This downloads a test API server on the first run.
test:
	go vet ./...
	assets="$$($(SETUP_ENVTEST) use $(ENVTEST_K8S) -p path)" && \
		test -x "$$assets/kube-apiserver" && KUBEBUILDER_ASSETS="$$assets" go test -race ./...

# Fail if the generated files do not match the Go types.
check: generate
	git diff --exit-code -- api config

# Run the rolling restart example against a local API server.
example:
	KUBEBUILDER_ASSETS="$$($(SETUP_ENVTEST) use $(ENVTEST_K8S) -p path)" go run ./examples/rolling-restart

# Build the coordinator image. This needs Docker.
image:
	docker build --build-arg VERSION=$(VERSION) -t $(IMAGE) .

# Write everything to install one version into one file. The namespace
# comes before what lives in it.
install-file:
	mkdir -p "$(DIST)"
	awk 'FNR == 1 && $$0 != "---" {print "---"} \
		$$1 == "image:" && $$2 == "$(IMAGE_NAME):dev" {sub(/:dev$$/, ":$(VERSION)")} \
		{print}' config/crd/*.yaml config/rbac/*.yaml config/manager/namespace.yaml \
		config/manager/service_account.yaml config/manager/deployment.yaml > "$(DIST)/install.yaml"
