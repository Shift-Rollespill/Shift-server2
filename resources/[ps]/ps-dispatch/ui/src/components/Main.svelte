<script>
  import { onMount, afterUpdate } from 'svelte';
  import { DISPATCH, removeDispatch, RESPOND_KEYBIND, IS_RIGHT_MARGIN } from '@store/stores';
  import { fly } from 'svelte/transition';
  import { timeAgo } from '@utils/timeAgo';

  let notifications = [];
  let scheduledRemovals = new Set();

  DISPATCH.subscribe(value => {
    notifications = value || [];
  });

  function removeNotification(id) {
    removeDispatch(id);
  }

  function queueRemovals() {
    notifications.forEach(notification => {
      const { data, timer } = notification;
      if (!data?.id || scheduledRemovals.has(data.id)) return;

      scheduledRemovals.add(data.id);
      setTimeout(() => {
        removeNotification(data.id);
        scheduledRemovals.delete(data.id);
      }, timer);
    });
  }

  onMount(queueRemovals);
  afterUpdate(queueRemovals);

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
</script>

<div class="w-screen h-screen flex {$IS_RIGHT_MARGIN ? 'justify-end' : 'justify-start'} items-start pointer-events-none">
  <div
    class="mt-[1.6vh] w-[56rem] max-w-[calc(100vw-4.8rem)] flex flex-col gap-[1rem]"
    class:ml-[2vh]={!$IS_RIGHT_MARGIN}
    class:mr-[2vh]={$IS_RIGHT_MARGIN}
  >
    {#each notifications.slice().reverse() as dispatch (dispatch.data.id)}
      {@const isHigh = dispatch.data.priority === 1}
      <div
        class="w-full overflow-hidden rounded-[0.5rem] border border-white/[0.06] shadow-[0_1.2rem_3rem_rgba(0,0,0,0.28)]"
        style="background: rgba(10, 18, 30, 0.92);"
        transition:fly="{{ x: $IS_RIGHT_MARGIN ? 400 : -400, duration: 300 }}"
      >
        <div
          class="flex min-h-[5.5rem] items-center justify-between gap-[1rem] px-[2rem]"
          style="border-bottom: 1px solid rgba(255,255,255,0.08);"
        >
          <div class="flex min-w-0 items-center gap-[0.9rem]">
            <span class="rounded-[0.3rem] border border-white/10 bg-white/[0.06] px-[0.85rem] py-[0.35rem] text-[1.3rem] font-extrabold leading-none text-white/75 shadow-[inset_0_1px_0_rgba(255,255,255,0.04)]">
              {dispatch.data.code}
            </span>
            <h3 class="min-w-0 truncate text-[2.1rem] font-extrabold leading-none text-white">
              {dispatch.data.message}
            </h3>
          </div>

          <span
            class="shrink-0 rounded-[0.25rem] border px-[0.9rem] py-[0.45rem] text-[1.15rem] font-extrabold leading-none tracking-widest uppercase"
            class:border-accent_red={isHigh}
            class:bg-accent_red/10={isHigh}
            class:text-accent_red={isHigh}
            class:border-accent_green={!isHigh}
            class:bg-accent_green/10={!isHigh}
            class:text-accent_green={!isHigh}
          >
            {getPriorityLabel(dispatch.data.priority)}
          </span>
        </div>

        <div class="space-y-[1.2rem] px-[2rem] py-[1.2rem]">
          <div class="flex min-w-0 items-center gap-[1rem] text-[1.6rem] leading-none text-white/65">
            <i class="fas fa-clock w-[1.6rem] text-center text-[1.35rem] text-white/45"></i>
            <span class="truncate"><b class="font-bold text-white/90">Tid:</b> {timeAgo(dispatch.data.time)}</span>
          </div>

          {#if dispatch.data.name}
            <div class="flex min-w-0 items-center gap-[1rem] text-[1.6rem] leading-none text-white/65">
              <i class="fas fa-user w-[1.6rem] text-center text-[1.35rem] text-white/45"></i>
              <span class="truncate"><b class="font-bold text-white/90">Navn:</b> {dispatch.data.name}</span>
            </div>
          {/if}

          {#if dispatch.data.information}
            <div class="flex min-w-0 items-start gap-[1rem] text-[1.6rem] leading-snug text-white/65">
              <i class="fas fa-comment w-[1.6rem] pt-[0.2rem] text-center text-[1.35rem] text-white/45"></i>
              <span><b class="font-bold text-white/90">{dispatch.data.informationLabel || 'Operasjonssentral'}:</b> {dispatch.data.information}</span>
            </div>
          {/if}

          <div class="flex min-w-0 items-center gap-[1rem] text-[1.6rem] leading-none text-white/80">
            <i class="fas fa-map-location-dot w-[1.6rem] text-center text-[1.45rem] text-accent_cyan"></i>
            <span class="truncate"><b class="font-bold text-white/90">Adresse:</b> {dispatch.data.street || '—'}</span>
          </div>
        </div>

        <div class="flex items-center gap-[0.8rem] px-[2rem] py-[1.1rem] text-[1.45rem] text-white/45" style="border-top: 1px solid rgba(255,255,255,0.07);">
          <span class="inline-flex items-center justify-center rounded-[0.3rem] border border-white/15 bg-white/[0.08] px-[0.7rem] py-[0.2rem] text-[1.15rem] font-bold text-white/60">
            {$RESPOND_KEYBIND || 'E'}
          </span>
          <span>Hold inne for å rykke ut</span>
        </div>
      </div>
    {/each}
  </div>
</div>
