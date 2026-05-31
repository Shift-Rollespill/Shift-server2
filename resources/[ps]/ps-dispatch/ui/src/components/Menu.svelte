<script>
  import { PLAYER, Locale, DISPATCH_MENU, DISPATCH_MUTED, DISPATCH_DISABLED, IS_RIGHT_MARGIN, processedDispatchMenu } from '@store/stores';
  import { fly, slide } from 'svelte/transition';
  import { timeAgo } from '@utils/timeAgo';
  import { SendNUI } from '@utils/SendNUI';
  import { onDestroy, onMount } from 'svelte';

  let activeCallId = null;
  let additionalUnitsVisible = {};
  let unsubscribe;

  $: menuRight = false;

  onMount(() => {
    unsubscribe = IS_RIGHT_MARGIN.subscribe((value) => {
      menuRight = value;
    });
  });

  onDestroy(() => {
    unsubscribe();
  });

  function toggleDispatch(id) {
    activeCallId = activeCallId === id ? null : id;
  }

  function CheckIfAttached(units, player) {
    for (let i = 0; i < units.length; i++) {
      if (units[i].citizenid === player) return true;
    }
    return false;
  }

  function toggleAdditionalUnits(callId) {
    additionalUnitsVisible[callId] = !additionalUnitsVisible[callId];
  }

  function getAdditionalUnitsCount(dispatch) {
    const maxVisibleUnits = 3;
    return Math.max(0, dispatch.units.length - maxVisibleUnits);
  }

  function toggleMargin() {
    menuRight = !menuRight;
    IS_RIGHT_MARGIN.set(menuRight);
  }

  function toggleMute() {
    DISPATCH_MUTED.update(value => !value);
    SendNUI('toggleMute', { boolean: $DISPATCH_MUTED });
  }

  function toggleAlerts() {
    DISPATCH_DISABLED.update(value => !value);
    SendNUI('toggleAlerts', { boolean: $DISPATCH_DISABLED });
  }

  function getJobLabel(jobs) {
    if (!jobs || jobs.length === 0) return 'POLITI';
    const job = jobs[0];
    if (job === 'leo') return 'POLITI';
    if (job === 'ems') return 'AMK';
    return job.toUpperCase();
  }

  function getPriorityLabel(priority) {
    if (priority === 1) return 'HØY';
    return 'LAV';
  }

  function getDispatchData(dispatch) {
    return [
      { icon: 'fas fa-clock', value: timeAgo(dispatch.time) },
      { icon: 'fas fa-user', value: dispatch.name },
      { icon: 'fas fa-comment', value: dispatch.information },
      { icon: 'fas fa-map-location-dot text-accent_cyan', value: dispatch.street },
      { icon: 'fas fa-user', label: 'Kjønn', value: dispatch.gender },
      { icon: 'fas fa-user-group', label: 'Enheter', value: dispatch.units.length },
      { icon: 'fas fa-phone', label: 'Nummer', value: dispatch.number },
      { icon: 'fas fa-gun', label: 'Våpen', value: dispatch.weapon },
      { icon: 'fas fa-car', label: 'Kjøretøy', value: dispatch.vehicle },
      { icon: 'fas fa-rectangle-list', label: 'Skilt', value: dispatch.plate },
      { icon: 'fas fa-droplet', label: 'Farge', value: dispatch.color },
      { icon: 'fas fa-car', label: 'Klasse', value: dispatch.class },
      { icon: 'fas fa-door-open', label: 'Dører', value: dispatch.doors },
      { icon: 'fas fa-compass', label: 'Retning', value: dispatch.heading },
    ];
  }

  function attachOrDetach(dispatch) {
    if (CheckIfAttached(dispatch.units, $PLAYER.citizenid)) {
      SendNUI('detachUnit', dispatch);
    } else {
      SendNUI('attachUnit', dispatch);
    }

    SendNUI('refreshAlerts');
  }
</script>

<div class="w-screen h-screen flex items-start justify-end {menuRight ? 'flex-row' : 'flex-row-reverse'} pt-[1.6vh]" transition:fly="{{ x: menuRight ? 400 : -400 }}">
  <div class="w-[3.8rem] flex flex-col gap-[0.8rem] mt-[0.2rem]" class:ml-[2.8rem]={!menuRight} class:mr-[2.8rem]={menuRight}>
    <button class="w-[3.8rem] h-[3.8rem] flex items-center justify-center rounded-[0.5rem] border border-white/[0.08] bg-dispatch_bg/90 text-white/55 shadow-[0_0.8rem_1.8rem_rgba(0,0,0,0.24)] hover:border-accent_cyan/50 hover:bg-accent_cyan/[0.08] hover:text-accent_cyan" on:click={() => SendNUI('refreshAlerts')}>
      <i class="fas fa-arrows-rotate text-[1.5rem]"></i>
    </button>
    <button class="w-[3.8rem] h-[3.8rem] flex items-center justify-center rounded-[0.5rem] border border-white/[0.08] bg-dispatch_bg/90 text-white/55 shadow-[0_0.8rem_1.8rem_rgba(0,0,0,0.24)] hover:border-accent_cyan/50 hover:bg-accent_cyan/[0.08] hover:text-accent_cyan" on:click={toggleMute}>
      <i class="fas fa-volume-{$DISPATCH_MUTED ? 'xmark' : 'high'} text-[1.5rem]"></i>
    </button>
    <button class="w-[3.8rem] h-[3.8rem] flex items-center justify-center rounded-[0.5rem] border border-white/[0.08] bg-dispatch_bg/90 text-white/55 shadow-[0_0.8rem_1.8rem_rgba(0,0,0,0.24)] hover:border-accent_cyan/50 hover:bg-accent_cyan/[0.08] hover:text-accent_cyan" on:click={toggleAlerts}>
      <i class="fas fa-{$DISPATCH_DISABLED ? 'bell-slash' : 'bell'} text-[1.5rem]"></i>
    </button>
    <button class="w-[3.8rem] h-[3.8rem] flex items-center justify-center rounded-[0.5rem] border border-white/[0.08] bg-dispatch_bg/90 text-white/55 shadow-[0_0.8rem_1.8rem_rgba(0,0,0,0.24)] hover:border-accent_red/50 hover:bg-accent_red/[0.08] hover:text-accent_red" on:click={() => SendNUI('clearBlips')}>
      <i class="fas fa-ban text-[1.5rem]"></i>
    </button>
    <button class="w-[3.8rem] h-[3.8rem] flex items-center justify-center rounded-[0.5rem] border border-white/[0.08] bg-dispatch_bg/90 text-white/55 shadow-[0_0.8rem_1.8rem_rgba(0,0,0,0.24)] hover:border-accent_cyan/50 hover:bg-accent_cyan/[0.08] hover:text-accent_cyan" on:click={toggleMargin}>
      <i class="fas fa-{menuRight ? 'hand-point-left' : 'hand-point-right'} text-[1.5rem]"></i>
    </button>
  </div>

  <div class="w-[56rem] max-w-[calc(100vw-7rem)] h-[97vh] overflow-auto pr-[0.4rem]" class:ml-[2vh]={!menuRight} class:mr-[2vh]={menuRight}>
    {#if $DISPATCH_MENU}
      <div class="flex flex-col gap-[1rem]">
        {#each $processedDispatchMenu as dispatch}
          {@const isHigh = dispatch.priority === 1}
          <div class="w-full overflow-hidden rounded-[0.5rem] border border-white/[0.06] shadow-[0_1.2rem_3rem_rgba(0,0,0,0.28)]" style="background: rgba(10, 18, 30, 0.92);">
            <button class="w-full text-left" on:click={() => toggleDispatch(dispatch.id)}>
              <div class="flex min-h-[5.5rem] items-center justify-between gap-[1rem] px-[2rem]" style="border-bottom: 1px solid rgba(255,255,255,0.08);">
                <div class="flex min-w-0 items-center gap-[0.9rem]">
                  <span class="text-[1.4rem] font-bold tracking-wide text-white/45 uppercase">{getJobLabel(dispatch.jobs)}</span>
                  <span class="text-[1.4rem] text-white/20">·</span>
                  <span class="rounded-[0.3rem] border border-white/10 bg-white/[0.06] px-[0.85rem] py-[0.35rem] text-[1.3rem] font-extrabold leading-none text-white/75 shadow-[inset_0_1px_0_rgba(255,255,255,0.04)]">{dispatch.code}</span>
                  <h3 class="min-w-0 truncate text-[2.1rem] font-extrabold leading-none text-white">{dispatch.message}</h3>
                </div>
                <span class="shrink-0 rounded-[0.25rem] border px-[0.9rem] py-[0.45rem] text-[1.15rem] font-extrabold leading-none tracking-widest uppercase {isHigh ? 'border-accent_red bg-accent_red/10 text-accent_red' : 'border-accent_green bg-accent_green/10 text-accent_green'}">
                  {getPriorityLabel(dispatch.priority)}
                </span>
              </div>

              <div class="space-y-[1.2rem] px-[2rem] py-[1.2rem]">
                {#each getDispatchData(dispatch) as field}
                  {#if field.value}
                    <div class="flex min-w-0 items-start gap-[1rem] text-[1.6rem] leading-snug text-white/65">
                      <i class="{field.icon} w-[1.6rem] pt-[0.15rem] text-center text-[1.35rem] text-white/45"></i>
                      <span class="min-w-0 {field.icon.includes('map-location-dot') ? 'text-white/80 truncate' : ''}">
                        {#if field.label}{field.label}: {/if}{field.value}
                      </span>
                    </div>
                  {/if}
                {/each}
              </div>
            </button>

            {#if activeCallId === dispatch.id}
              <div transition:slide={{ duration: 300 }}>
                {#if dispatch.units.length > 0}
                  <div class="mx-[2rem] mb-[1rem] flex flex-col gap-[0.4rem]">
                    {#each dispatch.units.slice(0, additionalUnitsVisible[dispatch.id] ? dispatch.units.length : 3) as unit}
                      <div class="flex h-[4.4rem] items-center rounded-[0.35rem] border border-white/[0.06] bg-white/[0.04] text-[1.35rem] font-medium text-white/70">
                        <p class="ml-[1.2rem] rounded-[0.25rem] bg-white/[0.07] px-[1rem] py-[0.2rem]">{unit.metadata.callsign}</p>
                        <p class="mx-[0.8rem] rounded-[0.25rem] px-[1rem] py-[0.2rem] uppercase {unit.job.type == 'leo' ? 'bg-[#004ca5]' : unit.job.type == 'ems' ? 'bg-[#e03535]' : 'bg-[#4b4b4b]'}">{unit.job.name}</p>
                        <p class="ml-[0.3rem] truncate">{unit.charinfo.firstname} {unit.charinfo.lastname}</p>
                      </div>
                    {/each}
                    {#if dispatch.units.length > 3 && !additionalUnitsVisible[dispatch.id]}
                      <button class="h-[4.4rem] rounded-[0.35rem] border border-white/[0.06] bg-white/[0.04] text-[1.35rem] font-medium text-white/70" on:click={() => toggleAdditionalUnits(dispatch.id)}>
                        +{getAdditionalUnitsCount(dispatch)} {$Locale.additionals}
                      </button>
                    {/if}
                  </div>
                {/if}

                <button class="flex w-full items-center gap-[0.8rem] px-[2rem] py-[1.1rem] text-[1.45rem] text-white/45" style="border-top: 1px solid rgba(255,255,255,0.07);" on:click={() => attachOrDetach(dispatch)}>
                  <span class="inline-flex items-center justify-center rounded-[0.3rem] border border-white/15 bg-white/[0.08] px-[0.7rem] py-[0.2rem] text-[1.15rem] font-bold text-white/60">
                    {dispatch.units.length} {$Locale.units}
                  </span>
                  <span>
                    {#if CheckIfAttached(dispatch.units, $PLAYER.citizenid)}
                      {$Locale.dispatch_detach}
                    {:else}
                      {$Locale.dispatch_attach}
                    {/if}
                  </span>
                </button>
              </div>
            {/if}
          </div>
        {/each}
      </div>
    {/if}
  </div>
</div>
