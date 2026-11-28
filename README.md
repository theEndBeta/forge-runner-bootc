# forge-runner

Forgejo runner template and builder using bootc.

## Deployment

### `bcvk`

[`bcvk`](https://github.com/bootc-dev/bcvk)

Set `RUST_LOG=debug` for verbose output.

```bash
bcvk libvirt run \
  -c qemu:///session \
  --filesystem btrfs \
  --name runner \
  --bind-ro "<host-cred-location>:/etc/forgejo/tokens" \
  forge.larkspur.casa/theendbeta/forge-runner-bootc:v0.0.1
```
