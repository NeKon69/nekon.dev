# Auto-generated justfile from template: nodejs.just

dap_bin := ""
dap_args := ""

main_build:
    npm run build

main_run:
    rsync -av --delete dist/ opencode@5.175.138.183:/var/www/nekon.dev-next

main_test:
    npm test

main_lint:
    npm run lint

main_deps:
    npm install
